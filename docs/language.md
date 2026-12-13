# The Morph language

Design draft, version 0.1. Status: proposal.

Morph is the language for writing Morphaion definitions as code: types, rules, requirements, processes, boards and change requests. Its goal is to describe processes mathematically and to manage them from that same description. Every construct has a formal meaning (section 8); a compiler checks a set of `.morph` files against the model, verifies properties such as process soundness, and turns them into the model's own events. Nothing in Morph adds new concepts; it is a writing surface for the concepts in [`model.md`](model.md). The language is layered: a small kernel, and packages on top that a model imports only when it needs them (section 2.1). What the constructs mean in detail (event order, evaluation, concurrency, outcomes) is fixed in [`semantics.md`](semantics.md).

> Morphaion as code: define the system the way infrastructure is defined with Terraform and policy with Rego.

## 1. Why a language

- **Precise.** Every line has one meaning. A missing reference, a wrong type or two conflicting rules are caught before anything is recorded.
- **Compact.** For agents, a Morph listing carries the same facts as prose in far fewer tokens and with no ambiguity. Context given to an agent is a Morph rendering of the relevant slice of the model.
- **Reviewable.** A change to a process is a diff; its review is a pull request. People and agents already work this way.
- **Round-trip.** The current model can be rendered back as Morph. Code and model never drift: the model is the truth, Morph is how it is written and read.

## 2. Design principles

1. **Declarative.** Morph says what must be true, never how to do it. There are no loops, no assignments and no user-defined functions.
2. **Total.** Every expression terminates and can be analysed statically, like Datalog. Arithmetic is linear and aggregates are stratified, which keeps every check decidable (section 8).
3. **Typed.** Every name resolves to a type in the model. Units are types: `48h`, `10_000 EUR`, `v4`.
4. **Reads like prose.** Keywords are plain English words, and only English: there are no localized keywords. A domain expert should be able to read a rule aloud.
5. **Names in any language.** Everything the modeller names (types, fields, states, steps, tags, roles, rules, processes) may be written in any language and script, so a model can use the vocabulary of the business it describes. See section 5.1.
6. **One way to say a thing.** A canonical formatter (`morph fmt`) fixes layout, so diffs show only meaning.
7. **Definitions are code, running work is data.** Types, rules, processes and boards are written in Morph. Individual orders, claims or votes are events; Morph only renders them for reading.
8. **A small kernel, the rest on demand.** The kernel has seven definitions: one for each primitive of the model (`type`, `event`, `relate`), and `extend`, `rule`, `derive` and `kind`. Every other construct is a *kind* that a package declares and a file imports. A todo list needs the kernel and one package; the life of a physical product takes a few more. The language grows by new packages, written in Morph, never by a larger kernel.

### 2.1 Layers: a kernel and packages

The model keeps a tiny seed and loads everything else as data (model section 3). The language does the same.

| Layer | Contents | What it is enough for |
|---|---|---|
| 0, kernel | `module`, `import`, `type`, `extend`, `event`, `relate`, `rule` (`when`, `require`, `because`), `derive`, `kind`; fields, expressions, units, names and their origins | Types, events and rules |
| 1, basics | `morph.lifecycle` (lifecycle, transition, guard, migrate), `morph.enum` | A todo list, an issue tracker |
| 2, organization | `morph.tags`, `morph.rules` (requirement, invariant, exclude, precedence, waivers), `morph.governance` (board, request, expects, assumes), `morph.vocabulary` (correspond), `morph.privacy` (personal, visible to, sealed) | Teams, policies, standards, consensus |
| 3, operations | `morph.process` (process and flow), `morph.time` (calendar, schedule, clock), `morph.observe` (metric), `morph.inquiry` (differential) | Long-running processes, physical products, operations |

A package uses only packages of its own layer or a lower one. The standard concepts (`Actor`, `Request`, `Component`, …) are not packages: they are types of the model, present in every model. Packages add ways of writing, not concepts. The code in sections 3 and 4 leaves out its import lines; the table says which package each construct comes from.

**A todo list** is the kernel and one package:

```
import morph.lifecycle

type Task {
  title: Text
  lifecycle  todo, doing, done
  transition todo -> doing -> done
}
```

**An issue tracker** adds an enumeration and a rule:

```
import morph.lifecycle
import morph.enum

type Issue : Request {
  title:    Text
  severity: enum { minor, major, critical }
  assignee: Actor
  lifecycle  open, in_progress, resolved, closed
  transition open -> in_progress -> resolved -> closed
  transition resolved -> in_progress              # reopened
}

rule CriticalIsAssigned on Issue {
  when    severity = critical
  require assignee != none
  because "Nobody may wait on a critical issue that no one owns"
}
```

**The life of a physical product** takes time and measurements as well:

```
import morph.lifecycle
import morph.time
import morph.observe

event Started { pump: Pump }
event Stopped { pump: Pump }

type Pump : Component {
  serial: Text
  lifecycle  designed, built, installed, in_service, retired
  transition designed -> built -> installed -> in_service -> retired
}

clock running_hours for Pump {
  initially stopped
  runs on Started
  stops on Stopped
}

metric vibration on Pump from port(Telemetry) query "vibration_rms" unit mm_s every 1m

rule Smooth on Pump {
  require vibration < 7 for 1h
  because "Bearings wear out fast above 7 mm/s"
}
```

When maintenance becomes a managed procedure, `morph.process` comes in the same way, and nothing already written changes.

**The system brings packages when they are needed.** Imports are always written in the file, so a reader sees at once what a file is built from, but nobody has to write them by hand. A file that uses a kind it has not imported fails `morph check`, which names the package that declares it; `morph fmt` adds the import:

```
$ morph check pumps.morph
pumps.morph:11: 'clock' is not imported. It is declared by morph.time (layer 3).
$ morph fmt pumps.morph
pumps.morph: added import morph.time
```

An agent writing Morph does the same: it writes what it means, and the toolchain completes the imports. A package the engine cannot run (section 2.2, `native`) is refused at this point, not at run time.

### 2.2 Kinds: how the language grows

A package is a module that declares kinds. A kind is a type whose instances are written as code: its patterns say how an instance is written, and the parts it has (its *slots*) are the fields of that type. The standard packages are written this way, and so can any organization or community write its own. This is `clock` from `morph.time`:

```
module morph.time

kind clock "Time that runs only while something is going on" {
  header   name: Name for subject: QName
  once     initially start: running | stopped
  many     runs on events: list of QName
  many     stops on events: list of QName
  many     resets on events: list of QName
  optional in calendar: QName
  native   morph.time.clock v1
}
```

A package states its layer in its module line (`module morph.time layer 3`) and may use only packages of its own layer or a lower one. A kind that only ever appears inside another kind is marked `bare`: its instances are written without the kind's name. `lifecycle_state` is one: in `lifecycle draft, in_progress { coding, review }, done` each state is an instance of it.

A kind gets its meaning in one of two ways:

- **`native`**: an engine capability, named and versioned. Lifecycles, processes, clocks, calendars and metrics need the run time, so their meaning lives in the engine. Importing a package whose capability the engine does not offer fails `morph check`.
- **`means`**: kernel definitions in which the slots appear by their labels. An instance is replaced by those definitions. An organization can capture its own recurring shape this way, without waiting for a new version of the language:

```
module acme.service
import morph.lifecycle

kind sla "A promise to pick up new work within a time" {
  header   name: Name on subject: Type
  once     respond within limit: Duration
  means {
    rule name on subject {
      require owner != none within limit of submitted
      because "Service level agreement"
    }
  }
}
```

```
import acme.service

sla FirstResponse on Ticket { respond within 4h }
```

What keeps growth safe:

- **The kernel does not grow.** A package never adds a reserved word; every keyword of a kind is contextual, so a field may still be called `clock`.
- **Parsing stays simple.** Imports come first, so the parser knows every kind before it reads a definition. `morph check` proves that each package keeps the grammar LL(2) and that no two kinds placed at the same point start alike. When two packages declare the same kind name, the file writes it in full (`time.clock`).
- **Checks stay decidable.** `means` expands only into kernel definitions and into instances nested in the instance, which are smaller, so expansion always ends and the result is total like the kernel. There are still no loops and no user-defined functions (principles 1 and 2). `morph check` checks the expansion like code written by hand and reports errors at the instance.
- **Kinds have a history.** A kind is a definition like any other: it has an owner, versions and a history, and changing it is a request. Every instance written against an earlier version keeps the meaning it had.

The full rules are in the grammar, part C; the standard packages are in part D.

## 3. A tour

### A first example

Someone is sad. Someone else tells a joke. Each liked joke lifts their mood one step: from sad to a smile, from a smile to laughter.

```
import morph.lifecycle

type Person : Actor {
  mood: lifecycle 😢, 🙂, 😄
}

event Joke { by: Person  text: Text }
event 👍   { by: Person  to: Joke }

extend Person {
  transition 😢 -> 🙂 -> 😄 on 👍 where 👍.to.heard_by(self)
}
```

Nothing here is specific to business. A type has a state (`mood`), events happen (`Joke`, `👍`), and a transition fires on its own when a matching event arrives. The lifecycle lists the states; transitions say which steps between them are allowed. A chain such as `😢 -> 🙂 -> 😄` means one step per event. When it fires, the system records the change as an event whose cause is the `👍`, so the question "how was this person at 20:15 yesterday, and why?" has an exact answer. Orders, claims and deployments work the same way.

### Definitions in parts

A definition does not have to live in one place. `type` declares a type once; any number of `extend` blocks, in any file, add to it. The compiler aggregates all parts into one definition. Each concern can sit with the people who own it: the mood in one file, humour in another, health in a third.

The model now changes: someone who is in pain is not cheered up by a joke, however sad they are. Nothing already written is edited; a new part is added:

```
event Ache   { by: Person  part: BodyPart }
event Relief { by: Person }

extend Person {
  body: lifecycle fine, 🤕
  transition fine -> 🤕 on Ache   where Ache.by = self
  transition 🤕 -> fine on Relief where Relief.by = self

  guard mood where self.body = fine
}
```

`guard mood` adds a condition to every transition of `mood`, wherever that transition was declared. The humour part stays as it was.

How parts are aggregated:

- **Union.** Fields, lifecycles, transitions and guards from all parts are combined. The same transition declared in two parts is one transition whose guards are joined with `and`.
- **Parts never undo each other.** A part may add new members and new conditions, but never removes a member or weakens a condition that another part declares. Removing something means editing the part that declared it, and that edit shows up as a change to that owner.
- **Order does not matter.** The result is the same whatever order files are read in, so parts can be split and moved freely.
- **Conflicts are errors.** Two parts that declare the same field with different types, or the same lifecycle with different initial states, fail `morph check`.
- **Seeing the whole.** `morph render Person` shows the aggregated definition, with every line marked with the part it came from.

What the change means at run time:

- **The joke and the like are still recorded.** A `👍` from someone in pain is a fact like any other; it just enables no transition, so the mood stays where it was.
- **Nothing is retroactive.** When the pain ends, the mood does not change by itself. The next liked joke works again.
- **A new version, without writing one.** Versions of a type are counted by the model, not written in the source. `morph plan` shows the effect of the new part: one new lifecycle, one guard on `mood`, and every existing person entering `body` at its first state, `fine`. `morph apply` opens a type-change Request; after approval the revision is recorded as one event group. A `migrate` block is needed only when the default (a new lifecycle starts at its first state) is not right.
- **History keeps its meaning.** Reactions recorded before the change were decided under the earlier version and stay as they were. Because history is a sequence of events, it can also be replayed under the new version as a what-if: "would she have laughed yesterday if the new rule had applied?"

### Types

```
type Payment : Component {
  amount:    Money
  initiator: Actor
  lifecycle  draft, ready, active, deprecated
  transition draft -> ready -> active -> deprecated
}

enum Severity { minor, major, critical }
```

A `type` compiles to a `TypeDefined` (or `TypeRevised`) event. Its parts may be spread over several `extend` blocks (see above). The model numbers each revision of a type; when a revision changes existing states, a `migrate` block says how existing instances enter it, as it does for a process. `lifecycle` lists the states, separated by commas; the first is the initial state. `transition` declares the allowed steps between them, as a chain or one at a time, with guards and roles when needed. The order of the list says nothing about the order of the steps, so a lifecycle may branch and loop:

```
type Claim : Request {
  amount: Money
  lifecycle  draft, submitted, assessed, paid, rejected
  transition draft -> submitted -> assessed
  transition assessed -> submitted                    # sent back for documents
  transition assessed -> rejected { by role(ClaimsLead) }
  transition assessed -> paid {
    by       role(ClaimsLead)
    requires assessment.done, fraud_check.passed
  }
}
```

Every state a transition names must be in a lifecycle of the type, so a misspelled state is an error, not a new state. A state with no transition leaving it is terminal.

A transition may start from more than one state:

```
type Ticket : Request {
  lifecycle  open, in_progress, waiting, resolved, closed, spam
  transition open -> in_progress -> resolved -> closed
  transition in_progress -> waiting -> in_progress
  transition [in_progress, waiting] -> open { by role(Support) }   # back to the queue
  transition waiting -> resolved after 14d
  transition resolved -> in_progress on CustomerReplied or ReopenRequested
  transition not closed -> spam { by role(Support) }
}
```

- **`[a, b] -> c`**: from any one of the listed states.
- **`* -> c`**: from any state of the lifecycle. A wildcard reaches terminal states too, which then stop being terminal.
- **`not a -> c`**, **`not [a, b] -> c`**: from any state but the ones named.
- Each form stands for one transition per source state. The target is never its own source; a self-loop is written out (`overtime -> overtime`).
- **`on A or B`**: whichever event comes first fires the transition. A `where` applies to the event that came.

### Nested states

A state may hold sub-states. The entity is then in several states at once, along one path: while it is in `review` it is also in `in_progress`.

```
type Change : Request {
  lifecycle  draft, ready, in_progress { coding, review, testing }, verifying, done, on_hold
  transition draft -> ready -> in_progress
  transition coding -> review -> testing -> verifying -> done
  transition review -> coding                          # changes requested
  transition in_progress -> on_hold { by role(Lead) }  # from any sub-state
  transition on_hold -> previous { by role(Lead) }     # back to where it was
}
```

- **Entering.** A transition into `in_progress` enters its first sub-state, `coding`, and the first sub-state of that, if it has any. The recorded state is always the innermost one.
- **Leaving.** A transition out of a state leaves from each of its sub-states: `in_progress -> on_hold` applies in `coding`, `review` and `testing`. A sub-state may also leave directly (`testing -> verifying`). Nothing leaves on its own when the last sub-state is reached; the step out is written down.
- **Names.** State names are unique across the whole lifecycle, so `review` needs no path, and a completed transition into it is the event `Change.review`. `Change.in_progress` is recorded when the entity enters `in_progress` from outside.
- **Asking.** `status = in_progress` holds in every sub-state of `in_progress`. To ask for exactly one sub-state, name it: `status = review`.
- **Sources.** `*` and `not` range over every state; leaving out a state leaves out its sub-states too.
- **`previous`.** As the last target, `previous` returns to the state the entity was in just before it last entered the source: from `on_hold` back to `review`, if that is where it was put on hold. It works with or without sub-states.

**Refining a state another team owns.** An `extend` part may add sub-states to an existing state:

```
extend Change {
  lifecycle  testing { unit, integration, acceptance }
  transition unit -> integration -> acceptance
}
```

Entities already in `testing` enter `unit`, as a new lifecycle starts in its first state. A part that refines a state it does not own adds transitions only between that state's sub-states, and leaves it only along steps the owner declared for the state itself. A team can split `testing` into three, but it cannot add `unit -> done` and skip `verifying`. The owner's lifecycle stays what agents and other teams rely on.

Parallel regions inside one state are not part of the language: independent states are separate named lifecycles.

### Events and reactions

Event types are declared with their fields:

```
event PaymentReceived {
  order:  Order
  amount: Money
}
```

A transition can be performed by an actor (`by role(...)`), fired by time (`after 30d`), or fired by an event (`on <Event>`). An event-triggered transition is a reaction: when a matching event is recorded and the `where` condition holds, the system performs the transition and records it with the triggering event as its cause.

```
type Order : Request {
  lifecycle  placed, paid, shipped

  transition placed -> paid on PaymentReceived
    where PaymentReceived.order = self and PaymentReceived.amount >= self.total
  transition paid -> shipped { by role(Warehouse) }
}
```

A transition is itself an event, so other transitions can react to it. A completed transition into state `s` of type `T` is the event `T.s` (for a named lifecycle, `T.field.s`), with the fields `subject`, `from` and `to`:

```
type Invoice : Knowledge {
  order: Order
  lifecycle  pending, due
  transition pending -> due on Order.shipped where Order.shipped.subject = self.order
}
```

Reactions never chain without end: the graph from event type to transition to event type must be acyclic ([`semantics.md`](semantics.md), section 6).

A type may carry more than one lifecycle, each as a named field (`mood: lifecycle …`), when an entity has independent states.

### Transitions that take time

A transition can take time: a payout runs for days, a delivery waits for the courier. Such a transition is **durable**. Like a step (section 4.1) it is two events, started and completed; it is synchronous only when both land in one event group. While it is in flight the subject stays in its source state, so "where was the claim at 20:15?" has an honest answer: *assessed, with a payout in flight*, not *paid*.

```
extend Claim {
  transition assessed -> paid {
    by       role(ClaimsLead)
    requires fraud_check.passed                   # checked when it starts
    does     step payout by agent(Payments)       # the work it waits for
    within   2d
    holds    self.amount <= self.policy.limit     # checked until it completes
    else     rejected                             # where an abort lands
  }
}

type Parcel : Component {
  lifecycle  ready, delivered, lost
  transition ready -> delivered on Dispatched where Dispatched.parcel = self {
    completes on DeliveryConfirmed or PickedUpAtLocker
    within   14d
    else     lost
  }
}
```

- **Start.** An actor (`by`), an event (`on`) or time (`after`) starts the transition. `requires` and `when` are checked once, at the start; if they fail, it does not start.
- **Completion.** `completes on` waits for an event; `does` (from `morph.process`) waits for a step or a sub-process. A durable transition always has `within`, so it always ends.
- **Stopping.** There are three checks, at three moments. `requires` and `when` stop the start. An `invariant` rejects any event group that would break it, so nothing is recorded. `holds` is checked while the transition is in flight: when it becomes false, the transition aborts. It also aborts when `within` passes or its work fails. The subject then moves to the `else` state, or stays in the source. The start and the abort both stay recorded, and outside effects are undone by the step's compensation (section 4.2).
- **Events.** A durable transition into `paid` records `Claim.paid.started`, then `Claim.paid` or `Claim.paid.aborted`. Other transitions react to any of them with `on`.
- **One at a time.** At most one transition of a lifecycle is in flight. Starting another transition of the same lifecycle meanwhile is rejected; the one in flight ends only by completing or aborting.
- **Steps and transitions.** A process step that performs a transition names it with `moves a -> b`, which must be a declared transition. A transition with `does` already names its work, so no step moves it.

### Relations

Relations are the third primitive, next to types and events. A relation type is typed and directed, and may carry fields:

```
relate plays:    Performer -> Character
relate consumes: Reaction  -> Species { n: Integer }
```

Each relation between two entities is created and ended by events, so the model knows who played which part, from when to when.

### Rules

```
rule SecondApproval on Payment {
  when    amount > limits.daily
  require approvals(distinct from initiator) >= 2
  because "2025 audit finding"
  source  doc("audit-2025")
}
```

A `rule` is Knowledge of the *rule* kind plus the standing Requirement that enforces it. A rule is **detective**: it is checked after the fact, and a violation raises an issue. Where a violation must never be recorded at all, write an **invariant**: it is checked when events are committed, and a change that would break it is rejected.

```
invariant WithinBudget on CostCenter {
  require sum(r.amount for r in reservations) <= budget
  because "Two approvals at the same moment must not overspend together"
}
```

An invariant is enforced on its consistency boundary, here one cost center: approvals reserve budget with an event in the same group, and two groups that read the same cost center cannot both commit unchanged. See [`semantics.md`](semantics.md), section 3. `because` keeps the human rationale next to the logic. A rule written by an agent compiles to `KnowledgeProposed`, never to an approved rule.

### Precedence

Rules from different sources can contradict. A precedence says which one prevails:

```
precedence LegalOrder {
  ranks  constitution > statute > regulation
  then   specific                  # a narrower scope prevails
  then   later                     # the rule adopted later prevails
}

rule ArchivesAct_s4 on PublicBody {
  rank    statute
  require personal_data.retention >= 10y
}

rule DataProtectionAct_s9 on PublicBody {
  rank    statute
  require personal_data.retention <= 5y
}

rule HospitalRecords_s2 on PublicHospital {
  rank    regulation
  require personal_data.retention >= 20y
  prevails over DataProtectionAct_s9          # an explicit exception
}
```

- **`rank`** places a rule in a precedence; rank names resolve to the precedence that declares them, so one module can use a legal order and another a company policy order.
- **`then specific`** and **`then later`** add specificity and recency, in the order written. A precedence may leave either out.
- **`prevails over`** names rules this one prevails over, whatever their rank.
- **`permit`** names a state the rules must leave room for: a legal permission, not access (who may perform a transition is a role, axiom 8). It is checked for consistency like a requirement and never enforced on the state. A permission that cannot hold together with the other rules is a conflict like any other; where it prevails, the rules that forbid its state are defeated.

```
rule HealthAct_s11 on Citizen {
  rank    statute
  permit  works_as(Nurse) when nationality = foreign
  because "Foreign nurses may work in public hospitals"
}
```

Obligation and prohibition need no clause of their own: an obligation is a `require`, a prohibition a `require` or an `invariant` that the state does not hold.

`morph check` finds every group of rules that cannot hold together and names the rules that cause it. Where precedence orders them, the losing rule is *defeated* for the instances concerned and reported as such; where it cannot, the conflict is reported as an Issue. See [`semantics.md`](semantics.md), section 2.4.

```
✗ conflict  ArchivesAct_s4 × DataProtectionAct_s9 on PublicBody
            retention >= 10y and retention <= 5y
            resolved: DataProtectionAct_s9 prevails (LegalOrder: later)
```

### Properties

Properties are the fields of a type. An `enum` field takes one of a fixed set of values; `open` allows untyped key-value pairs that rules cannot depend on.

```
type Service : Component {
  owner: Team
  tier:  enum { critical, standard, internal }
  sla:   Duration
}

type ImportedIssue : Request {
  extra: open
}
```

### Tags

A tag is a concept with its own identity, not a string:

```
namespace team     single
namespace security

tag compliance "Subject to an external standard" {
  namespace security
}

tag pci "Handles payment card data" {
  namespace security
  broader   compliance
  synonyms  "PCI-DSS", "card-data"
  owner     role(SecurityLead)
}

tag legacy_auth "Old authentication flow" {
  deprecated replaced_by auth_v2
}
```

A `single` namespace allows at most one of its tags per entity, so `team:payments` works like a property. Rules can be scoped to tagged entities:

```
rule PciReview on Component tagged pci {
  require approvals(role(Security)) >= 1
  because "Card data changes need a security review"
}
```

`tagged pci` also matches entities tagged with any narrower tag of `pci`. Tags can be derived:

```
derive tagged(c: Component, high_risk) {
  tagged(c, pci) and c.tier = critical
}
```

Applying a tag to a running entity is an event, not Morph code: Morph declares the vocabulary and the rules, events record who tagged what and when.

### Requirements with time

```
requirement OwnerWithin48h on Claim {
  require owner != none within 48h of submitted
}

requirement StableErrorRate on PaymentService {
  require error_rate < 1% for 7d
}
```

`within` and `for` are the temporal operators; they compile to the temporal-logic conditions in the model.

### Arithmetic and aggregates

Conditions can compute. Arithmetic is linear (sums, differences, multiples of a constant, percentages), and aggregates summarize a relation, optionally filtered and over a recent window:

```
rule WithinBudget on PurchaseRequest {
  require amount <= cost_center.budget
                    - sum(r.amount for r in cost_center.requests where r.approved)
}

rule ThreeWayMatch on PurchaseRequest {
  require abs(invoice.amount - amount) <= 2% of amount
}

derive split_order(r: PurchaseRequest) {
  sum(x.amount for x in r.requester.requests
      where x.supplier = r.supplier over last 7d) > 5_000 EUR
}
```

`sum`, `count`, `min`, `max`, `avg`, `exists` and `every` are reserved words; `exists(x for x in xs where c)` is true when some element meets the condition, and `every(x for x in xs where c)` when every element does. A time can also be compared with a recent window that ends at a reference time: `o.valid_at in last 30s before valid_at` (`before` defaults to now). Two variables are never multiplied, a divisor is always a constant, and an aggregate never depends on itself; within those limits every condition stays decidable.

### Metrics

A measurement is declared before a requirement uses it, so its source is known and a typo is caught:

```
metric error_rate on Service from port(Monitoring)
  query "rate(http_errors[5m]) / rate(http_requests[5m])" unit % every 1m

requirement HealthyService on Service {
  require error_rate < 0.5% for 30m
}
```

A value the model must not compute itself, because it is not linear (a clinical formula, a rating) or not arithmetic at all (a probability from a decision-support tool), is a *computed* metric: a named, versioned function of the entity's own fields, supplied by an adapter.

```
metric bsa on Patient computed by port(ClinicalCalc)
  function "mosteller" from weight, height
  unit m2 range 0.2 to 3.5

rule CisplatinDoseByBSA on Prescription {
  when    medication.substance = cisplatin
  require dose_mg <= 100 * patient.bsa
}
```

Each value is recorded with the inputs it was computed from and the function's version, and is never recomputed by the model. When an input changes, the value is stale and rules that use it are unknown until the adapter records a new one. In the consistency check the metric is a variable within its range, so `100 * patient.bsa` stays linear. See model 6.5 and [`semantics.md`](semantics.md), section 2.5.

### Calendars and schedules

```
calendar ReleaseFreeze {
  zone    "Europe/Berlin"
  freeze  "Fri 16:00-24:00", "2026-12-20..2027-01-05"
}

calendar BusinessDays {
  zone     "Europe/Berlin"
  working  "Mon-Fri 09:00-17:00"
  holidays "DE-BE"
}

schedule PrimaryOnCall for role(OnCall)
  rotates [@john_doe, @jane_doe, @richard_roe] every 1w starting "2026-12-07 09:00" in BusinessDays

rule NoDeployInFreeze on Release {
  require DeployStarted.valid_at not in ReleaseFreeze
}

requirement AnswerInTwoDays on Ticket {
  require answered within 2d in BusinessDays of opened
}
```

A schedule decides who holds a role at each moment. Swaps and overrides are events, so "who was on call at 03:12?" has an exact answer.

### Clocks

A clock counts only the time something is going on:

```
clock ResponseClock for Ticket {
  initially running
  stops  on WaitingForCustomer
  runs   on CustomerReplied
  in     BusinessDays
}

requirement FirstAnswer on Ticket {
  require answered within 4h on ResponseClock of opened
}

clock ShotClock for Possession {
  initially running
  stops  on Whistle, Timeout
  runs   on BallLive
  resets on Possession
}
```

- **`runs on`**, **`stops on`** and **`resets on`** name the events that start, pause and zero the clock for one instance of the type after `for`; `initially` says whether it starts running.
- **`in <calendar>`** counts only the time inside the calendar, so a ticket clock can pause both at night and while waiting for the customer.
- **`within … on <clock> of …`** counts a duration on a clock, as `in <calendar>` does on a calendar. A process timer can use one too: `after 45m on GameClock`.

A deadline on a stopped clock does not come nearer. Because a clock may stop for good, a timer on a clock never ends a wait on its own: `morph check` asks for a wall-clock timer next to it. See [`semantics.md`](semantics.md), section 1.5.

### Personal data and visibility

```
type Application : Request {
  candidate_name: Text   personal
  cv:             File   personal
  salary_offer:   Money  visible to role(HiringManager), role(HR)
}

event Scorecard sealed until submitted_by(reader) {
  application: Application
  score:       Integer
}

event Quote sealed until rfq.deadline visible to role(Buyer) {
  rfq:   RFQ
  price: Money
}

requirement CandidateDataErased on Application {
  when    status = rejected
  require personal_data.erased within 180d of status.entered_at
}
```

- **`personal`** fields are stored apart from events, encrypted per person. Erasing destroys the key: the facts stay, the person can no longer be identified.
- **`visible to`** limits who may read a field, or a whole type when written in its header (`type Salary : Component visible to role(HR) { … }`).
- **`sealed until`** records an event at once but hides its payload until the condition holds, for the reader in `reader`. Reading restricted or sealed data is itself recorded.

### Waivers

```
requirement SecondInterview on Application {
  require interviews >= 2
  waivable by role(HeadOfHR)
}
```

A waiver is a decision recorded at run time for one instance, with a reason, an approver and an expiry. Waived requirements are reported as waived, never as satisfied.

### Processes

```
process ClaimHandling v4 {
  step intake       by role(ClaimsAgent)
  step assessment   by role(Expert)      only if claim.amount > 10_000 EUR
  step fraud_check  by agent(FraudBot)
  step payout       requires assessment.done, fraud_check.passed

  migrate from v3 {
    open claims finish on v3
  }
}
```

A process is a Component whose steps are child components joined by flow relations. `only if` makes a step conditional; `requires` guards entry to a step. A new version must say how open instances migrate (axiom 6).

### Boards and consensus

```
board ArchitectureBoard {
  members [@john_doe, @jane_doe, @richard_roe, agent(Reviewer)]
  quorum  3
  veto    @richard_roe
  humans  at least 1
  agents  advisory
}
```

A `board` is a collective Actor plus a consensus Requirement template. Decisions of the board are derived from individual vote events.

### Change requests

```
request REQ-481 "Bulk payments" {
  goal     G7
  affects  payment
  must     tests.pass, contract.unchanged("api/v1"), SecondApproval
  expects  weekly_manual_payment_hours < 20h within 90d of done
  assumes  "Most manual payment work is single payments entered one by one"
             tested against baseline
  owner    agent(Coder)
  reviewer @john_doe
}
```

`must` and `expects` separate output from outcome:

- **`must`** lists completion requirements: was the work done right? The request cannot be done until each holds with evidence.
- **`expects`** lists outcome requirements: did the work have the effect it was made for? They are measured after the request is done, within their window, and never block completion.
- **`assumes`** names what the request rests on, and `tested against` says how: against a `baseline` (the same measure before) or a `control(…)` group. Each assumption starts *untested*. When the window closes, a met outcome makes it *supported*. A missed outcome always opens an issue, even if every `must` passed; it makes the assumption *contradicted* only if it was tested against something and no confounder (an outside factor that moved the same measure) was recorded, and *inconclusive* otherwise. See [`semantics.md`](semantics.md), section 5.

When several assumptions compete to explain one case, they form a differential:

```
differential Cause for Encounter {
  candidates  "Heart failure", "Anaemia", "Chronic kidney disease"
  exclusive
  chosen by   role(AttendingPhysician)
}
```

At run time, `Finding` events support a candidate or rule it out, more candidates can be added, and an authorized actor records a `CandidateChosen` decision. In an `exclusive` differential, choosing one rejects the others; when all are ruled out, the differential raises an Issue. Incidents use the same construct for root causes, without `exclusive`. See [`semantics.md`](semantics.md), section 5.1.

Beliefs are recorded at run time, not declared: a `BeliefStated` event gives a holder, a statement, a degree and its grounds, and an `Asserted` event records what someone said. Rules and derivations read them:

```
rule ReviewWhenTheBoardDoubts on Decision {
  require belief(ArchitectureBoard, self.rests_on) > doubtful
  because "A decision the board now doubts is reviewed"
}

derive misled(r: Request) {
  exists(a for a in Asserted where a.statement in r.assumptions and insincere(a))
}
```

`belief(holder, statement)` is the holder's latest degree of belief in the statement, or `none` if nothing is recorded. Degrees are an ordered enumeration, *disbelieved* < *doubtful* < *suspected* < *likely* < *certain*, so ordinary comparisons apply and no new syntax is needed. `mistaken(holder, statement)` and `insincere(assertion)` are derived. See [`semantics.md`](semantics.md), section 5.2.

Outcomes can also be written on a request type as templates, measured for every instance:

```
type Application : Request {
  expects review_rating >= meets within 180d of hired
}
```

A goal is a request whose requirements are all outcomes; requests serve it through `goal`, which records a `contributes_to` relation. The model records what was expected and what was measured. It does not claim that one request caused the result, since several requests and outside factors can move the same measure.

Change requests may be written in Morph, for example by an agent proposing work. Operational requests (orders, claims) are created through events by the systems that run them.

### Derivations

```
derive impacted(r: Request, c: Component) {
  affects(r, c)
  or impacted(r, d) and depends_on(c, d)
}
```

`derive` defines a derived relation in Datalog style. The standard derivations (impact, conflict, blocked, needs_review) ship with the standard library; teams add their own.

## 4. Control flow

Processes run steps in sequence, in parallel, by choice, after waiting for something outside, or as sub-processes. Morph has one construct for each, and each maps to a known Petri-net pattern, so `morph check` can prove that a process cannot deadlock or leave work behind.

### 4.1 Every step is asynchronous

In the model, only events change state. A step is therefore two events: **started** and **completed**. Synchronous and asynchronous differ only in the distance between them:

- **Synchronous:** start and completion land in one atomic event group. An adapter call either returns within its timeout and the step completes, or the whole group is not applied.
- **Asynchronous:** start and completion are separate events, minutes or weeks apart.

Where a process instance currently stands (its *marking*: which steps are active, which are complete) is derived from these events, like any other state. A durable transition (section 3) has the same two events.

### 4.2 Constructs

**Sequence.** Steps run in the order written.

**Parallel split and join.**

```
process Onboarding v1 {
  step contract  by role(HR)

  parallel {
    step laptop    by role(IT)
    step account   by agent(Provisioner)
    step training  by role(Manager)
  } join all

  step first_day by role(Manager)
}
```

`join all` waits for every branch, `join any` for the first, `join at least k` for any k of them. There is deliberately no inclusive OR-join of the BPMN kind: its meaning is ambiguous and it is hard to verify. The explicit joins use the same threshold logic as board decisions.

**Exclusive choice.**

```
choose {
  when claim.amount > 10_000 EUR -> step expert_assessment by role(Expert)
  otherwise                      -> step auto_assessment   by agent(Assessor)
}
```

Conditions are evaluated in order; `otherwise` is required unless the conditions are proven to cover every case.

**Waiting for an outside event.**

```
wait DocumentsReceived match claim.id
  within 14d else step remind by agent(Notifier)
```

`match` gives the correlation key that ties an incoming event to this instance. Every `wait` must have a timeout (`within … else …`) or be part of a `first` block; a wait that can last forever is rejected by `morph check`.

**Race (deferred choice).**

```
first {
  wait CustomerAccepted match claim.id -> step payout
  after 30d                            -> step close_inactive
}
```

Whichever happens first wins; the other branches are withdrawn.

**Blocks and ending.** A branch holds one flow or a block of flows in braces. A process runs `for` one type with a lifecycle, usually a request type. A step that changes the subject's state says so with `moves a -> b`, naming one of the subject's declared transitions. `end <state>` finishes the instance, withdraws everything still running and moves the subject into that terminal state of its lifecycle. `morph check` proves that the state is terminal and reachable from wherever the `end` stands, so where a process ended and where its subject stands always agree:

```
first {
  wait MetricBreached match release.service -> {
    step rollback by agent(Deployer)
    end rolled_back
  }
  after 30m -> {
    step widen by agent(Deployer)
    first { … }
  }
}
```

**Collection windows.**

A window opens on a trigger, collects matching events until a closing trigger, and only then evaluates what it collected. "First come wins", "last bid wins", "highest sealed bid wins" and "wait for three applications" are all windows with different settings.

```
collect Bid match auction.id {
  open    at auction.start
  close   at auction.deadline
  extend  5m when Bid within 5m of close
  late    accept within 30s by valid_at
  keep    last per actor
  select  max(amount)
  ties    by earliest recorded_at
  if none -> step cancel_auction
  then    step award with selected
}
```

| Clause | Meaning |
|---|---|
| `open` | When collection starts: `at <time>`, `on <Event>`, or `on first <Event>` (the first matching event opens the window and is collected) |
| `close` | When collection ends: `at <time>`, `after <duration>`, `after <duration> of silence`, `when count >= n`, `on <Event>`, or several joined with `or` |
| `extend` | Moves the close when an event arrives near it (a soft close, against last-second bids) |
| `late` | Whether an event that happened before the close but was recorded after it still counts, judged by its valid time |
| `keep` | What is kept before selection: `all`, `first per actor`, `last per actor` |
| `select` | The evaluation: `first`, `last`, `nth(k)`, `max(field)`, `min(field)`, `all`, or a consensus requirement |
| `ties` | How equal candidates are ordered; required whenever `select` can tie |
| `if none` | What happens when the window closes empty; required |
| `then` | The step that receives the result as `selected` |

Common settings:

| Scenario | `open` | `close` | `keep` / `select` |
|---|---|---|---|
| Last bid wins | `at start` | `at deadline` | `select last` |
| Sealed bid | `at start` | `at deadline` | `keep last per actor`, `select max(amount)` |
| Second-price (Vickrey) | `at start` | `at deadline` | `keep last per actor`, `select max(amount)`, price `second(amount)` |
| First come wins | `on first Request` | `when count >= 1` | `select first` |
| First three applications | `at start` | `when count >= 3` | `select all` |
| Alert grouping | `on first Alert` | `after 10m of silence` | `select all` |
| Board vote | `on ProposalOpened` | `at deadline or when all voted` | a consensus requirement |

A board decision (section 3) is a collection window whose selection is its consensus rule.

**Multiple instances.**

```
for each item in order.items {
  step pick by role(Warehouse)
} join at least 1 then step partial_ship
  join all        then step final_ship
```

One branch per item, created at run time. Several joins may watch the same set of branches.

**Sub-processes.**

```
call process FraudCheck with claim
```

The sub-process is its own request, linked to the parent with `child_of`. The parent step completes when the child completes. Add `async` to continue without waiting; the child's result can then be awaited later with `wait`.

**Synchronous calls.**

```
invoke port(Payments) timeout 5s
```

Calls an adapter through its port. The result and the step's completion are recorded in the same event group.

**Compensation.**

```
on failure compensate {
  step reverse_payout by agent(Payments)
}
```

When a later step fails, completed steps are undone in reverse order by their compensating steps (a saga). Nothing is deleted: the original events stay, and the compensation is recorded on top of them.

### 4.3 Workflow patterns

The constructs cover the most used patterns from the Workflow Patterns catalogue (van der Aalst et al.).

| Pattern | Morph | Petri-net form |
|---|---|---|
| Sequence | steps in order | Transitions in a chain |
| Parallel split | `parallel { … }` | One transition puts tokens in several places |
| Synchronization | `join all` | A transition that needs a token on every input |
| Partial join | `join at least k` | A transition enabled by k of n inputs |
| Exclusive choice | `choose { when … otherwise }` | A guarded choice with one outcome |
| Deferred choice | `first { … }` | Branches that compete for one token |
| Collection window | `collect … { open … close … select … }` | A coloured place that accumulates event tokens between two timed transitions, followed by an aggregate |
| Multiple instances | `for each … join …` | A run-time number of parallel branches |
| Message wait | `wait Event match key` | A transition fired by an outside event |
| Timer | `within`, `after` | A transition fired by a time event |
| Sub-process | `call process` | A nested net |
| Compensation | `on failure compensate` | A reverse path for completed work |

### 4.4 Run time

- **Time is an event.** When a timer fires, the system actor records a `TimerFired` event. Replaying history, for example to test a new process version against last quarter's events, then fires the same timers at the same points and gives the same result.
- **Correlation.** Incoming events are routed to instances by their `match` key.
- **Idempotency.** An outside event delivered twice is recognized by its ID and applied once.
- **Late events are judged by valid time.** Every event has a valid time and a recorded time, so "did this bid arrive before the close?" has an explicit, auditable answer: the `late` clause decides, and the decision is recorded.
- **Selection is a pure function.** A window's evaluation is an aggregate over the collected events; replaying history gives the same winner.
- **Joins are rules.** Readiness of a join is a derived fact, for example:

  ```
  derive join_ready(j: Join, i: Instance) {
    join_all(j) and not ( branch(j, b) and not completed(b, i) )
  }
  ```

### 4.5 What `morph check` proves

- **No deadlock:** a `join all` never waits for a branch that a `choose` may skip.
- **No orphaned work:** every parallel branch flows into a join or to the end, so a finished process leaves nothing running.
- **No endless wait:** every `wait` has a timeout or a competing branch. A timer on a clock does not count on its own, because a clock may stop for good.
- **Complete choices:** every `choose` either has `otherwise` or provably covers all cases.
- **Compensation coverage:** every step that changes something outside the system and can be followed by a failure has a compensating step, or is marked `irreversible`.
- **Windows always close:** every `collect` has a closing trigger that is guaranteed to fire (a time, a duration or a count bounded by one), not only an outside event.
- **Windows always decide:** every `collect` has `if none`, and a `ties` rule whenever its selection can tie.

## 5. Grammar

The full grammar is in [`grammar.ebnf`](grammar.ebnf), written in W3C EBNF so that railroad diagrams can be generated from it. It has four parts, in layers: the kernel syntax (A), the lexical grammar that defines the tokens (B), how a kind is declared and how its instances are written (C), and the standard packages, layer by layer (D). The outline of the kernel:

```
File        ::= LanguageVersion? ModuleDecl? Import* Definition*
Definition  ::= 'internal'? ( TypeDef | ExtendDef | EventDef | RuleDef | DeriveDef | KindDef | Instance )
Member      ::= Field | Extension
Extension   ::= Instance            # an instance of an imported kind placed here
Expr        ::= AndExpr ( 'or' AndExpr )*
```

Points worth knowing:

- **Line breaks carry no meaning.** Layout is left to `morph fmt`.
- **Few reserved words, and a fixed set.** Only the words that start a kernel definition (`module`, `import`, `type`, `extend`, `event`, `relate`, `rule`, `derive`) and the fixed words of expressions (`and`, `or`, `not`, `self`, `none`, `true`, `false`, and the aggregates `sum`, `count`, `min`, `max`, `avg`, `exists`, `every`) are reserved. A few more are reserved for future use, with no meaning yet, so that the kernel can grow without breaking models that used them as names: `package`, `use`, `export`, `public`, `private`, `let`, `assert`, `scenario`, `fact`, `implies`, `xor`, `unknown`, `always` and `eventually` (grammar B.6). Every other keyword is contextual, including every keyword of every kind: `by`, `when`, `close` or `clock` are keywords only where a kind expects them, so a field may still be called `by`. `kind` and `internal` start a definition only at the top of a file, so they are contextual as well (`author.kind = agent` still works). A package never adds a reserved word.
- **LL(2).** Two tokens of lookahead are always enough, which keeps the parser and the language server simple.
- **Comments** start with `#` and run to the end of the line.

Names in `PascalCase` are types and definitions; names in `snake_case` are fields, steps and states. `@name` is a person, `agent(Name)` an agent, `role(Name)` a role.

### 5.1 Names in any language

Keywords are fixed and English. Names are free: any identifier the modeller chooses may use any language and script.

```
type Schadensfall : Request {
  betrag: Money
  lifecycle  gemeldet, geprüft, bezahlt
  transition gemeldet -> geprüft -> bezahlt
}

process 審査 v1 {
  step 受付  by role(窓口)
  step 判定  by role(審査員)
}

tag datenschutz "Contains personal data" {
  namespace compliance
}
```

Rules for names:

- **Identifier syntax** follows the Unicode identifier rules (Unicode Standard Annex #31): a letter of any script, then letters, digits, combining marks and `_`. Reserved words (section 5) cannot be used as names; contextual keywords can.
- **Normalization.** Names are compared after Unicode normalization to NFC, so the same word typed on different keyboards is the same name. `morph fmt` writes names in NFC.
- **Exact matching.** Names are case-sensitive and never case-folded. Case mappings differ between languages (the dotted and dotless i are the usual example), so folding would make the same file mean different things in different locales.
- **Case conventions** (`PascalCase` for types, `snake_case` for fields and steps) apply only to scripts that have letter case. In other scripts any form is accepted; `morph check` uses the declaration, not the spelling, to tell a type from a field.
- **Confusable names.** `morph check` warns when two names in one model look alike but differ (for example a Latin `a` and a Cyrillic `а`), and when one name mixes scripts (Unicode Technical Standard #39). This prevents look-alike names from hiding a different rule.
- **Emoji are names too.** Unicode's default identifier rules do not count emoji as letters; Morph extends them so that an emoji, or a run of emoji, is a valid name (`😢`, `👍`, `🚀`). An emoji is taken as one user-perceived character (a grapheme cluster), so joined sequences such as 👨‍👩‍👧 and skin-tone variants are single names.
- **Look-alike emoji.** Skin-tone and presentation variants are distinct names (`👍` is not `👍🏽`). `morph check` warns when one model uses names that differ only by such a variant, or emoji that are easily mistaken for each other (😀 and 😃).
- **A plain alias.** Any name, emoji or not, may carry an alias that is easier to type or search: `😢 as sad`. Both refer to the same thing; `morph fmt` keeps the form the author used.
- **Strings are free text.** Descriptions, `because` rationales and tag labels are plain strings in any language.

A model can therefore be written entirely in the business's own vocabulary while the language around it stays the same everywhere.

### 5.2 Modules: one word, several meanings

In one organization the same word often means different things in different units. In sales a *customer* is a company with a signed contract; in support it is anyone who opens a ticket; in finance an *account* is a ledger account, in IT a login. Forcing one meaning on everyone produces a model that is wrong for most of them. Domain-driven design calls each such area a *bounded context*. In Morph it is a module.

```
module sales owner role(SalesArchitect)

type Customer "A company we sell to, from first contact to the end of the contract" : Actor {
  contract_value: Money
  stage: lifecycle prospect, won, churned
  transition prospect -> won -> churned
}
```

```
module support owner role(SupportLead)

type Customer "Anyone who has opened a ticket, with or without a contract" : Actor {
  tier: enum { free, standard, premium }
}
```

```
module reporting

import morph.vocabulary
import sales
import support

correspond sales.Customer to support.Customer as narrower
  because "Every sales customer can open tickets; most ticket openers have no contract"

rule ChurnRisk on sales.Customer {
  require count(t for t in self.tickets where t.severity = high over last 30d) < 5
}
```

- **A module per meaning.** A file names its module on its first line (after an optional `morph v…`), and a module may span several files. A file without a module line belongs to the module `main`; the short examples elsewhere in this document leave it out. Inside a module its own names need no qualifier; from outside they are written in full (`sales.Customer`) or imported under an alias (`import billing.Invoice as Bill`).
- **The meaning is written down.** The string after a type name says what the word means *in this module*. Agents and people reading the model see the definition that applies, not a guess.
- **Relations between meanings are explicit.** `correspond` (from `morph.vocabulary`) says how two names correspond: `same`, `narrower`, `broader`, `overlapping`, or `different` (the same word for unrelated things). A relation is knowledge, with a reason, so it can be reviewed and changed like any other.
- **Ambiguity is an error.** A file that imports two modules with the same short name must qualify it. `morph check` also warns when two modules define the same name with no `correspond` between them, because that is exactly where misunderstandings start.
- **Modules have owners.** A module's owner approves changes to its definitions. Another module may `extend` a type it does not own; the part is visible as foreign and goes through the owner's approval.
- **Internal names stay internal.** A definition marked `internal` is not visible outside its module, so a team can change it without affecting others.

Tag namespaces (section 3) are a separate, smaller thing: they group tags inside a module.

### 5.3 Names that change

Names evolve: a *customer* becomes a *client*, a team renames a state, a type moves to another module. In Morph a definition is known by a stable identity, not by its name, so renaming is a change of one attribute, not a deletion and a new creation.

```
module sales

type Client renamed from Customer
  "A company we sell to, from first contact to the end of the contract" : Actor {
  contract_value: Money
  stage: lifecycle prospect, signed renamed from won, churned
  transition prospect -> signed -> churned
}
```

- **`renamed from`** links the new name to the old one, for types, fields, states, events, rules, steps and processes. Moving a definition between modules is a rename too: `renamed from crm.Customer`.
- **Without it, the meaning changes.** `morph plan` would otherwise show a deleted type and a new one, and every existing instance would lose its type. With it, the plan shows a rename: no instance, relation or event is touched.
- **Old names keep working for a while.** References that use the old name still resolve, with a deprecation warning from `morph check`. `morph fmt --rename` rewrites them. When no reference is left, the old name can be dropped.
- **History keeps the names it had.** A rename is an event with a valid time, so the model knows what something was called at any moment: "show last year's report with last year's names" and "show it with today's names" both have exact answers.
- **Collisions are caught.** A new definition may not take a name that is still in use as an old name of another, within the same module.

### 5.4 Merging and splitting

Modules, definitions and whole organizations join and divide over time. Morph says where something came from, so identities, instances and history follow:

```
morph v0.2
module commerce merged from [sales, billing] owner role(CommerceArchitect)

# sales.Customer (section 5.2) is divided by its stage.
type Lead split from sales.Customer where stage = prospect
  "A company we are talking to, without a contract" : Actor { }

type Client split from sales.Customer where stage != prospect
  "A company with a contract, current or past" : Actor {
  contract_value: Money
}

# Two records of the same payer become one.
type Payer merged from [sales.BillingContact, billing.Account]
  "Whoever receives and pays our invoices" : Actor { }
```

- **`merged from [ … ]`** joins several definitions, or several modules, into one. Instances of the old types become instances of the new one; their history stays theirs.
- **`split from … where …`** takes the part of a definition chosen by a condition on its instances. The rest stays where it was, or goes to another `split from`. `morph check` proves that the conditions together cover every instance exactly once.
- **Instances merge and split by events.** Finding that two customer records are the same customer is a fact about the running world, so it is an event (`IdentitiesMerged`), not code; an agent may propose matches, and they stay proposed until approved.
- **Organizations** merge the same way at a larger scale: the acquired company's model arrives as its own modules with its full history, `correspond` records how the two vocabularies relate, and conflicting rules surface as issues.

Every merge and split has a valid time, so `morph render --at 2025-03-01` shows the model as it stood on that day: its modules, names, rules and policies, and `--as-known-at` shows it as it was known at another moment.

### 5.5 The language and the model change too

Nothing is fixed for ever, including Morph and the rules of Morphaion itself.

**The language has versions, and so does each package.** The kernel changes rarely; packages change more often, each with its own versions and owner, so a new kind or a revised one never needs a new language version. A file may start with the version of the kernel it is written in:

```
morph v0.2
module sales
```

The compiler reads every supported version, `morph fmt --upgrade` rewrites a file to the current one, and `morph check` reports constructs that a newer version has replaced.

**Most axioms are policies, written in Morph.** The model separates a small kernel from policies (see [`model.md`](model.md), section 5). Policies, such as "agent knowledge stays proposed until approved" or "a request is done only with evidence", are ordinary rules in the `morphaion` module:

```
module morphaion owner ModelGovernanceBoard

rule AgentKnowledgeProposed on Knowledge {
  when    author.kind = agent
  require approvals(role(KnowledgeOwner)) >= 1
  because "Agent output stays proposed until a person with authority approves it"
}
```

An organization changes a policy the way it changes anything else: a request with a plan, an approval by the module's owner and, where needed, a migration. Because parts never weaken each other (section 3), a policy cannot be relaxed quietly from another module; it is changed where it is defined, and the change is on record. Every past decision stays judged by the policy that was in force when it was made.

**The kernel changes only by a new epoch.** The few axioms that make change recordable at all (events are kept, every event has one actor and two times, identity does not depend on names) can change too, but only by starting a new epoch of the model. Each event carries the epoch it was recorded under, a new epoch comes with a translation of earlier history, and replay reads every event under the axioms of its own epoch.

## 6. Toolchain

| Command | What it does |
|---|---|
| `morph fmt` | Formats files canonically, and adds the imports a file needs and removes those it does not use |
| `morph check` | Parses, resolves names and types (naming the package that declares a kind a file uses without importing it), checks that imported packages keep the grammar unambiguous, finds unreachable rules, and finds groups of rules that cannot hold together, naming the rules that cause each and how precedence resolves it |
| `morph plan` | Compares the files with the current model and shows the effect: types that change, open instances that migrate, requests a rule now blocks, rule conflicts added and removed |
| `morph apply` | Opens a type-change Request with the plan attached; after approval, records the change as one atomic event group |
| `morph render` | Writes a slice of the current model as Morph, for review or as agent context. `--at <time>` renders the model as it stood at that moment, `--as-known-at <time>` as it was known then |
| `morph check --against <library>` | Compares the model with a standard or policy written as a requirement library and reports every gap (section 9) |

A language server (LSP) gives editors completion, go-to-definition and inline errors.

`plan` and `apply` use the model's own rules. Changing a type is a Request (axiom 6), so a Morph change to a process goes through the same approval and audit trail as any other change.

## 7. Compilation

```
.morph files → parse → resolve names → type-check → diff with model
             → plan (impact) → type-change Request → approval
             → event group: TypeRevised, KnowledgeProposed, RequirementDefined, …
```

The compiler never writes state directly. Its only output is events, so everything Morph changes is versioned, attributed to an actor and reversible by a compensating change.

## 8. Formal semantics

The purpose of Morph is to describe processes mathematically and to manage them from the same description. Every construct therefore has one formal meaning, and the compiler's job is to produce that meaning, not just events. The table below names the formal object behind each construct; [`semantics.md`](semantics.md) defines event order and replay, three-valued evaluation, stratification, concurrency, process results and outcomes, and says which guarantee comes from which layer.

| Morph construct | Formal object | What it makes provable |
|---|---|---|
| `type` + fields + relations | A sort in a typed graph schema (a category of types and relation labels) | Every relation in the model connects allowed types |
| `lifecycle`, `transition` | A labelled transition system: states (a tree when states are nested, the active state being a path from the root to a leaf), transitions, guards, roles. A set, wildcard or exclusion as source is one transition per source state; a transition out of a state is inherited by its sub-states; `previous` is one transition per state the source can be entered from; a durable transition is a start and a completion or abort, with an in-flight marker on the source state | Which states are reachable and which are terminal; no instance gets stuck; every durable transition ends |
| `type` with `extend` parts | The merge of all parts: union of members, conjunction of guards | The aggregate does not depend on the order of parts; a part can never remove another part's members or weaken its guards |
| `event`, `transition … on` | Event types as sorts; reactions as transitions labelled by an event type and a guard | At most one reaction fires per event and entity; reactions cannot trigger each other in an endless loop |
| `process` with `step`, `only if`, `requires` | A workflow net (a Petri net with one start and one end place) | Soundness: every case can finish, nothing is left running, no dead steps |
| `parallel`, `join`, `choose`, `first`, `for each`, `wait` | Standard workflow-net patterns (section 4.3) | No deadlock, no orphaned branch, no endless wait |
| `collect` | A coloured Petri-net place between two timed transitions, plus an aggregate over the collected tokens | The window always closes and always yields one deterministic result |
| `rule`, `requirement` | A predicate over the state graph, with linear arithmetic, evaluated to satisfied, violated or unknown | Consistency: every group of rules that cannot hold together is found and named by a minimal core (decidable by SMT); precedence says which rule prevails |
| `precedence`, `rank`, `prevails over` | A strict partial order over rules; defeasible evaluation in a lower stratum | Which rule applies when rules conflict, and that no conflict goes unreported |
| `clock` | A piecewise-linear function of time, folded from start, stop and reset events | Deadlines on paused time; stays in linear arithmetic |
| `differential` | A group of assumptions with findings, a choice and, if exclusive, mutual rejection (stratified Datalog) | Which candidates are open, chosen, ruled out or rejected, and when a differential is exhausted |
| `belief`, `mistaken`, `insincere` | Relations folded from belief and assertion events, indexed by holder and time | What any actor held true at any moment, and where that differed from the model or from what they said |
| `invariant` | A predicate checked at commit, with optimistic concurrency on its consistency boundary | No committed event group ever breaks it, whatever runs at the same time |
| `sum`, `count`, `min`, `max`, `avg`, `exists` | Stratified aggregation in Datalog | An aggregate never depends on itself; evaluation ends in one fixed point |
| `metric` | A named observation, bound to a port, a query and a sampling interval | Every measure a requirement uses has a known source |
| `calendar`, `schedule` | Sets of time intervals; a function from time to role holder, derived from events | Durations in business time are exact; the role holder at any moment is known |
| `personal`, `visible to`, `sealed until` | A read-permission relation; payloads behind per-person keys | No role reads sealed data before its condition; erased data stays erased while the facts remain |
| `waivable by` | A requirement whose result may be *waived* for one instance by a Decision | Waivers are counted apart from satisfied requirements |
| Branch blocks, `end`, `for` | A sub-net per block; `end` is a transition to the final place that withdraws remaining tokens and moves the subject to a terminal state | Soundness still holds; the process result and the subject's lifecycle agree |
| `tag`, `namespace`, `broader` | A concept hierarchy (a partial order) with a classification relation | Every tag in use is defined; no cycles in `broader`; single-valued namespaces hold |
| `within`, `for` | A formula of metric temporal logic | Deadlines and durations can be monitored and checked |
| `expects`, `assumes … tested against …` | An outcome formula evaluated over a window after completion; each assumption it tests moves to supported, contradicted or inconclusive | Completion never depends on an outcome; no assumption is contradicted without a stated comparison and an absence of recorded confounders |
| `board` | A threshold function over vote events | A decision is reached exactly when the quorum and veto conditions hold |
| `derive` | A Datalog program; its meaning is the least fixed point | Derivations always terminate and give one result |
| `migrate` | A map from the states of version n to those of version n+1 | Every open instance has a defined place in the new version |
| `module`, `import`, `internal` | A name space per module; a qualified name is the pair of module and name | Every reference resolves to exactly one definition; nothing internal is used from outside |
| `correspond … as …` | A typed correspondence between concepts of two modules | Every name shared by two modules is either related or reported |
| `morph v…`, policies in `morphaion`, epochs | Each event is interpreted under the language version, policy versions and kernel epoch in force when it was recorded | Changing a rule of the model never changes how the past is judged |
| `renamed from` | Identity is fixed; the name is a time-indexed attribute of the definition | A rename changes no instance, relation or event; references by old names resolve to the same identity |
| `merged from`, `split from … where …` | Identity merge and split with a valid time; a split is a partition of instances by conditions | Merged instances keep their history; split conditions cover every instance exactly once |
| The whole model over time | A fold over the event sequence, indexed by valid time and recorded time | Any past state can be rebuilt exactly, as known at any moment |

From these, `morph check` can answer questions a reviewer would otherwise judge by eye:

- **Soundness of a process:** can every case reach the end, with no step that can never run?
- **Deadlock:** is there a state from which no transition is allowed for anyone?
- **Rule conflicts:** do two rules require incompatible conditions on the same component?
- **Migration coverage:** does every state of the old version map to a state of the new one?
- **Responsibility gaps:** does every transition have at least one role permitted to perform it, or an event or a time that fires it?
- **States:** is every state that a transition, an `else` or a `moves` names declared in a lifecycle? Does a wildcard leave a lifecycle without a terminal state?
- **Refinement:** does a part that refines a state it does not own add only transitions between that state's sub-states, and leave it only along the owner's steps? Is any state called `previous`?
- **Durable transitions:** does every durable transition have `within`, and is no transition both moved by a step and given a `does`?
- **Part conflicts:** do two parts of one type declare the same field or lifecycle differently?
- **Reaction conflicts:** can one event enable two transitions of the same entity at once, or can reactions keep triggering each other without end?
- **Aggregate recursion:** does an aggregate depend, directly or through derivations, on its own result?
- **Leaks:** can a role read a sealed or restricted payload, directly or through a derived fact, before it is allowed to?
- **Retention coverage:** does every type with `personal` fields have an erasure requirement?
- **Shared names:** do two modules define the same name without a `correspond` between them? Does a file use a short name that two imports provide?
- **Renames:** does a change remove a definition and add a similar one where a `renamed from` was probably meant? Are deprecated old names still in use?
- **Splits:** do the conditions of all `split from` definitions of one source cover each instance exactly once?
- **End states:** is every `end` a terminal state of the subject's lifecycle, reachable from where it stands?
- **Invariant boundaries:** does an invariant read so widely that it would serialize much of the system?

Management uses the same objects at run time. The transition system decides which actions are allowed now; the temporal formulas raise issues when a deadline passes; the Datalog program keeps impact, conflicts and blocked requests up to date. One definition, read by a mathematician, a reviewer, an agent and the running system, with the same meaning for each.

## 9. Compliance and gap analysis

A standard, a regulation or an internal policy can be written in Morph like anything else. Comparing it with the model of what an organization actually does then becomes a formal check instead of a spreadsheet exercise. A worked example is in [`examples/iso27001`](../examples/iso27001/).

### 9.1 Three layers

| Layer | Written as | Says |
|---|---|---|
| **Standard** | `requirement` with a `source` | What must be true. Shared by every organization that adopts the standard. |
| **Interpretation** | `rule … satisfies <requirement>`, or `exclude <requirement> because "…"` | How this organization reads each requirement: a concrete, checkable rule, or a decision that it does not apply |
| **Practice** | types, processes, `step … satisfies <rule> records <Event>` | What the organization actually does, and which evidence each step leaves |

```
requirement A_5_3 on Organization {
  because "Conflicting duties are kept apart"
  source  standard("ISO/IEC 27001:2022", "A.5.3")
}

rule NoSelfApproval on AccessRequest satisfies A_5_3 {
  require approver != requester
  because "Nobody approves their own access"
}

exclude A_7_4 because "Fully remote company with no premises of its own"
```

Writing the interpretation is people's work. An agent may propose `satisfies` links and readings; like any agent-produced knowledge they stay *proposed* until an authorized actor approves them. The text of a standard is never needed in the model: a clause number in `source` and the organization's own summary are enough.

### 9.2 What the comparison finds

`morph check --against <library>` gives every requirement of the library one result:

| Result | Meaning | How it is found |
|---|---|---|
| Proven | Every path of the process guarantees the rule, and the step records evidence | Model checking over the workflow net finds no counterexample |
| Refuted | A rule exists, but the process does not guarantee it | The tool shows one path that breaks it, for example a branch that skips a review |
| No evidence | A step claims to satisfy a rule but records no event | The step has no `records` clause |
| Needs judgement | The rule depends on a human approval or a qualitative judgement | Reported with its owner and the date of the last approval |
| Uncovered | No rule, step or exclusion refers to the requirement | Traceability over `satisfies` and `exclude` (Datalog) |
| Excluded | A decision says the requirement does not apply | Shown with its reason, which can itself be reviewed |

Compliance is not the same as effect. A management system can prove every control and still miss what the standard is for, such as fewer incidents. Written as `expects` on the goals the controls serve, intended outcomes are measured beside the gap report, so both questions get an answer: are we compliant, and is it working?

Beyond single requirements, the same checks used for any model apply across the layers: separation of duties (a role constraint that a process breaks), timing (a yearly requirement served by a process that runs every 18 months), contradictions between a standard and an internal policy, and the reverse direction: controls that no requirement asks for.

### 9.3 Design time and run time

- **Design time: model against model.** Can the defined processes satisfy the standard at all? Because a change to a process is a Request, `morph plan` shows which requirements a change would break before it is applied.
- **Run time: events against model.** Did what actually happened satisfy the standard? People can step outside a well-designed process; the event history shows where. With valid and recorded time, an auditor's question "were we compliant on the audit date, as known on that date?" has an exact answer.

### 9.4 Several standards and new versions

- **Shared clauses.** Management system standards share one structure. When one organization adopts several of them, a rule may satisfy requirements from more than one library, and one piece of evidence serves all of them.
- **A new edition of a standard** is a new version of its library. A `migrate` block maps old requirements to new ones, and `morph check` reports every old requirement that has no place in the new edition.

### 9.5 Limits

- **The result is only as good as the model.** A process model that does not match reality gives a false sense of compliance at design time. The run-time check closes this gap, because it looks at real events.
- **Qualitative requirements** ("appropriate", "adequate") cannot be proven by a machine. The model records who judged them, when and on what basis, and shows when that judgement is due again.

## 10. Open questions

- **Name and extension:** `Morph` and `.morph` are working names.
- **Package versions and sources:** how a file pins a package version (`import morph.time v2`?), and where packages from outside the standard set come from (a registry, a repository path as in Go modules, or the model itself, since kinds are definitions in it).
- **Expression library:** which built-in functions ship first (`approvals`, `tests.pass`, `contract.unchanged`, …), and how verification adapters register new ones.
- **Overrides across modules:** whether, and how, a team may tighten or relax a rule owned by another module.
- **Units:** money with currency conversion, and physical units beyond time and money.
- **Rendering for agents:** how much rationale (`because`) to include by default when Morph is used as context.
