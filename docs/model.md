# The Morphaion model

Version 0.1, draft.

## 1. Purpose

Morphaion describes a changing system (a codebase, a set of business processes, an organization) with a small number of concepts, so that:

- every process can be reduced to the same concepts,
- humans and AI agents can define, change and manage processes in one shared model,
- the reason behind every state can be traced back through time.

## 2. Principles

1. **Type and instance.** Every entity has a type. Types are entities too, so they can be versioned and changed. Changing a type is an ordinary Request.
2. **Immutability.** Nothing is deleted or overwritten. Every change is an Event. Undoing is a new, compensating Event.
3. **Two layers.** Agents and the rule engine work with the core concepts. People work with patterns that compile down to them.
4. **Everything changes, and every moment can be seen.** Not only states change: types, names, modules, organizations, rules and the model's own axioms all have a history. Whatever exists has a period in which it was valid, and the whole picture, the model of the model included, can be rebuilt for any moment *t*, as it was known at any moment *r*. This is the fabric everything else is woven on.

## 3. Core: three primitives

```go
type Entity struct {
    ID   ID
    Type ID // the type is itself an Entity
}

type Relation struct {
    ID     ID
    Type   ID
    Source ID
    Target ID
}

type Event struct {
    ID         ID
    Type       ID
    Actor      ID        // exactly one actor
    Targets    []ID      // entities or relations the event affects
    Payload    map[string]any
    ValidAt    time.Time // when it is true in the world
    RecordedAt time.Time // when the system learned it
    Causes     []ID      // events that led to this one
    Group      *ID       // atomic change set
    Epoch      int       // the kernel epoch the event was recorded under
}
```

- An entity's attributes are **not stored**. They are derived from its events.
- Relations are created and ended by events, so every relation has a validity interval.
- Events are the only immutable record. Everything else is computed from them, in a fixed order: valid time, then causes before effects, then recorded time, then ID. The exact rules for order, event groups, conflicts and retroactive corrections are in [`semantics.md`](semantics.md).
- **Personal data is the one exception to permanence.** It is not stored in event payloads but referenced from them, so it can be erased without rewriting history (see 4.13).

### Meta layer

`Type` is an entity whose type is itself. A type definition carries:

- an attribute schema,
- a relation schema (which relation types may connect it to which targets),
- a lifecycle (states, transitions, guards, permitted roles),
- the event types allowed on its instances.

Types are defined and revised through events (`TypeDefined`, `TypeRevised`), so versioning and history come for free.

**Identity, not name.** Every definition (a type, a field, a state, an event type, a rule, a process) is known by its ID. Its name is an attribute like any other, changed by a `Renamed` event with a valid time. Renaming therefore never touches instances, relations or events, references made under an old name still resolve, and the name something had at any moment can be asked for. Names live in **modules** (see 4.15).

### Bootstrap

The system starts from a tiny seed: the `Type` type, the `Actor` type and one system actor. Everything else, including the eleven standard concepts, their lifecycles and the policy axioms (section 5), is loaded as events from that system actor into the `morphaion` module. The standard concepts and the policies are data, not code, so they can change like any other definition.

The Morph language follows the same principle (see [`language.md`](language.md), section 2.1). Its kernel is small and fixed; every other construct, such as a lifecycle, a process or a clock, is a *kind*: a type whose instances are written as code. Kinds are declared in packages (`morph.lifecycle`, `morph.process`, …), loaded like any other definition and imported only by the models that use them. A kind adds a way of writing, never a concept: its instances are entities and events of the model.

## 4. Standard library: eleven concepts

| Concept | What it is | Primitive |
|---|---|---|
| Actor | Entity type | Entity |
| Component | Entity type | Entity |
| Knowledge | Entity type (3 subtypes) | Entity |
| Request | Entity type | Entity |
| Requirement | Entity type | Entity + verification predicate |
| Issue | Entity type **or** derived view | Entity / rule |
| Event | Primitive | Event |
| Relation | Primitive | Relation |
| Lifecycle | Part of a type | Type entity |
| Time | Dimension | The two time fields of Event |
| State | Derived | `fold(Events ≤ t)` |

### 4.1 Actor

Anything that can act: a human, an agent, a system, or a **collective** (board, committee, team).

- Attributes: kind, capacity, cost quota
- Relations: `member_of → Actor`, `has_permission → Component`, `may_read → Type or field`, `expert_in → Knowledge`, `delegates → Actor` (see 6.2)
- **Who holds a role** can be fixed, or follow a **schedule** (a rotation with overrides, see 4.9). Each handover is an event, so the holder at any moment is known exactly.
- Events: `ActorRegistered`, `PermissionGranted`, `CapacityChanged`

### 4.2 Component

The thing that is worked on or changes: a service, module, process, activity, role, department, stock, policy, document, output.

- A **process definition is a Component**. Its steps are child components and its flow is made of relations.
- Attributes: kind, version, quantitative values (stock, balance)
- Relations: `part_of`, `depends_on`, `flows_to`, `implements → Knowledge`
- Groups of components express scope (project, bounded context, team area). A **module** is such a group that also owns a set of names and their meanings (see 4.15).
- Has its own lifecycle: planned, active, deprecating, removed.

### 4.3 Knowledge

Meaning and justification. Subtypes: **Concept** (glossary), **Rule** (business constraint), **Decision** (with options and rationale).

- Every piece of knowledge has a **source** (regulation, expert, document, agent inference, observation) and a **confidence**: *proposed* → *approved* → *retired*.
- An **assumption** is knowledge that has not been approved. A request may name the assumptions it rests on, and how they will be tested (against a baseline or a control). The request's outcomes then move each assumption from *untested* to *supported*, *contradicted* or *inconclusive* (see 4.5 and [`semantics.md`](semantics.md), section 5).
- Relations: `derived_from`, `applies_to → Component`, `justifies`, `contradicts`, `corresponds_to → Concept` (how a term of one module relates to a term of another: same, narrower, broader, overlapping or different)
- **Differentials.** Several assumptions can compete to explain one thing: candidate diagnoses for a patient's symptoms, candidate root causes of an incident. A *differential* groups them on a request. Findings support a candidate or rule it out; an authorized actor chooses one. In an *exclusive* differential, at most one candidate is the explanation, so choosing one contradicts the others. When every candidate is ruled out, the differential is *exhausted*: an Issue of the missing-knowledge kind. See [`semantics.md`](semantics.md), section 5.1.
- **Beliefs.** Knowledge says what the organization holds true. A *belief* says what one actor holds true: a person, an agent, a board. It has a holder, a statement (a claim, an assumption or a candidate of a differential), a degree (*certain*, *likely*, *suspected*, *doubtful* or *disbelieved*) and the grounds it rests on. Beliefs are events, so what someone believed at any moment, and why, has an exact answer. A belief can be wrong, unseen by others, or at odds with what its holder says: an *assertion* (what an actor states) and a belief (what it holds) are recorded apart. An agent's working assumptions are its beliefs; they become the organization's knowledge only by being proposed and approved (axiom 12). See [`semantics.md`](semantics.md), section 5.2.
- Every Rule becomes executable through one or more standing Requirements.

### 4.4 Request

The intent to bring the system into a certain state.

- **Type and instance:** "Claim notification" is a Request type; each claim file is an instance. The type is bound to a process definition, and each instance records which version of it it started on.
- **Revision:** never overwritten; every `RequestRevised` event is a new revision.
- **Relations:** hierarchy (goal → request → sub-request), dependency, supersession, split and merge, `addresses → Issue`, `affects → Component`, responsibility roles → Actor.
- **Value and priority:** value, urgency, effort and contribution to a goal. Priority is derived.
- **Output and outcome:** completion requirements say whether the work was done right; outcome requirements say whether it had the intended effect (see 4.5). A request also names the assumptions it rests on, and links to the goals it serves with `contributes_to`.
- Change requests (a new feature, a process change) and operational requests (an order, a leave request, a claim) are the same concept.

### 4.5 Requirement

A verifiable condition on the state. Three subtypes:

| Subtype | Asks | When | Effect |
|---|---|---|---|
| **Completion** | Was the work done right? | Before a request can be done | Blocks completion until satisfied with evidence or waived |
| **Standing** | Is this always true? | Continuously | Raises an Issue while violated; as an *invariant*, rejects changes that would break it (see below) |
| **Outcome** | Was it the right work, did it have the intended effect? | After a request is done, within a window | Never blocks; a miss raises an Issue and bears on the request's assumptions |

- **Status.** For each instance a requirement is *satisfied*, *violated*, *unknown* (not enough information, for example no evidence yet), *waived* or *defeated* (a conflicting rule prevails over it, see 6.4). Unknown is not violated. See [`semantics.md`](semantics.md), section 2.
- **Invariants and rules.** A standing requirement is either detective, checked after the fact and reported as an Issue, or preventive, an invariant checked atomically when events are committed, so that two simultaneous approvals cannot together overspend a budget. See [`semantics.md`](semantics.md), section 3.
- **Outcomes and assumptions.** An outcome such as "manual payment work below 20 hours a week within 90 days" tests the assumptions its request rests on. A met outcome makes them *supported*. A missed one makes them *contradicted* only when the request said how they would be tested and no confounder (an outside factor that moved the same measure) was recorded; otherwise *inconclusive*.
- **Goals** take two forms: a time-bound goal is a request whose requirements are all outcomes ("churn below 5% by the end of Q2"); a lasting goal is a standing requirement ("churn below 5% every quarter").
- **Attribution is not claimed.** Several requests can serve one goal and outside factors move metrics too. The model records what was expected, when it was measured and what was found; it does not assert that one request caused the result.
- **Template and instance:** a Request type carries requirement templates, completion and outcome alike, that are verified per instance. Quality of hire, for example, is an outcome template on the application type.
- **Verification kinds:** automated test, contract, metric, temporal condition, human approval. Each kind is an adapter behind the verification port.
- **Metrics are declared,** not assumed: each names its observation port, its query, its unit and its sampling interval. A requirement can only refer to declared metrics. A *computed* metric is a declared function of the entity's own values, supplied by an adapter, for what the model does not compute itself (6.5).
- **Arithmetic and aggregates:** conditions may use linear arithmetic (sums, differences, multiples by a constant, percentages) and aggregates (`sum`, `count`, `min`, `max`, `avg`, and `exists`) over relations and time windows, for example a budget check or a matching tolerance.
- **Waivers:** a requirement may declare who can waive it. A waiver is a Decision with a reason, an approver, one instance and an expiry; it is reported, never silent (see 6.3).
- **Time conditions:** deadlines, SLAs, durations ("below 1% for 7 days").
- **Constraints:** budget, cost ceiling, resource limits.
- **Guards:** lifecycle transitions and process branches (BPMN gateways) are guarded by requirements.
- **Consensus rules** are requirement templates (see 6.1).

### 4.6 Issue

A gap between what is expected and what is.

- **Derived:** the state violates a requirement. Not stored; it exists while the violation holds.
- **Observed:** reported by an actor before any rule covers it (a bug report, a complaint, a metric anomaly, a regulatory change).
- Kinds: deviation, missing knowledge (an open question), conflict (two requests affect the same component, two or more rules cannot hold together and no precedence resolves it (6.4), two events set the same value at the same valid time), risk, **missed outcome** (a request was done but did not have its intended effect), **invalidated transition** (a retroactive correction removed the ground a past action stood on).
- Resolved observed issues produce new Knowledge and Requirements. This is how the system learns.

### 4.7 Event

The only thing that changes state. Kinds: creation, change, lifecycle transition, **evidence** (a requirement was verified), approval, assignment, comment, vote, cancellation, compensation.

- **Event group:** events that must hold together. All are applied or none.
- **Outputs** (a PR, a document, a new process version) are components produced or changed by events.

### 4.8 Lifecycle

Part of a type definition: its states, and the transitions allowed between them.

- Every entity type has one: Request, Component, Knowledge, Issue.
- The states are a declared, finite set; the first is the initial state. The transitions form a graph over them, so a lifecycle may branch and loop. A transition may start from one state, from any of several, from any state, or from any state but some. A state with no transition leaving it is terminal.
- A type may carry several independent lifecycles, each a named field. The entity is in exactly one state of each.
- A state may hold sub-states. The entity is then in a path of states at once (`in_progress` and `review`), never in two siblings. A transition into a state enters its first sub-state; a transition out of a state leaves from all of its sub-states. A transition may return to the state the entity was in before (`previous`).
- A process runs **for** one type with a lifecycle, usually a request type. Its steps declare the transitions they perform, and its end results are terminal states of that lifecycle, so where a process ended and where its subject stands always agree.
- Request core: Draft → Ready → In progress → Verifying → Done, and from any state Revise, On hold or Cancelled. Teams customize it by adding sub-states inside these states: a team that refines a state it does not own adds steps only between that state's sub-states, and leaves it only along the core's own steps. See [`semantics.md`](semantics.md), section 4.2.
- Transitions are event types, guarded by requirements, permitted to roles. A transition is performed by an actor, fired by an event or fired by time, and its completion is an event that can fire other transitions.
- A transition may take time (a **durable** transition): it starts, is in flight, and then completes or aborts, as a step does. While it is in flight the entity stays in the source state. A condition that must keep holding aborts it when it fails, and so does its time limit; an abort leads to a declared fallback state or back to the source. See [`semantics.md`](semantics.md), section 4.1.
- Time-triggered transitions: escalation when an SLA is breached, suspension after inactivity.

### 4.9 Time

- **Bitemporal:** valid time (when it was true) and recorded time (when it was learned).
- **Calendars** (working hours, holidays, freeze periods, a time zone) are declared and named. Durations can be counted in a calendar ("within 2 days in business days"), and conditions can ask whether a moment falls in a calendar ("not during a release freeze").
- **Clocks** measure time that runs only while something is going on: playing time that stops on every whistle, an SLA that pauses while waiting for the customer. A clock belongs to one entity, starts, stops and resets on events, and may count only the time inside a calendar. Durations can be counted on a clock as on a calendar ("within 4 hours on the response clock"). A clock is derived from events, never stored. See [`semantics.md`](semantics.md), section 1.5.
- **Schedules** say who holds a role when: a rotation, a start, an interval, and overrides recorded as events.
- Periodic triggers create requests at fixed times.

### 4.10 State

A snapshot at a moment, never stored, always derived:

```
State(t) = fold(apply, State₀, Events ≤ t)
```

Projections (open requests, component health, actor workload) and metrics (cycle time, SLA compliance, first-pass acceptance) are queries over state.

### 4.11 Relation

Typed, directed links with validity intervals.

- Structural: `part_of`, `depends_on`, `implements`, `groups`
- Intent: `contributes_to` (request → goal), `assumes` (request → knowledge), `satisfies` (rule or step → requirement)
- Flow: `precedes`, `triggers`, `parallel`, `conditional` (the condition is a requirement)
- Knowledge: `justifies`, `references`, `evidences`, `contradicts`
- Responsibility (RACI): responsible, accountable, consulted, informed
- Type: `instance_of`, `version_of`, `specializes`
- Classification: `tagged` (see 4.12)
- Authority: `delegates` (Actor → Actor, see 6.2)

A schema decides which relation types may connect which entity types. ArchiMate's relation set is a good reference.

### 4.12 Properties, tags and relations

Three ways to say something about an entity. Choosing the right one keeps the model clean.

| | What it is | Example | In the model |
|---|---|---|---|
| **Property** | A value that belongs to one entity | amount, priority, due date | A field of the type; changed by `AttributeSet` events |
| **Tag** | A shared class that groups many entities by meaning | `pci`, `customer-critical`, `tech-debt` | A Knowledge Concept plus a `tagged` relation |
| **Relation** | A link to one specific other entity | depends on the payment service | A Relation |

Rule of thumb: a measured or assigned value is a property; a class that many things share is a tag; a link to a particular thing is a relation.

**Properties** are declared fields of a type. Their values are derived from events, so every property has a full history on both time axes. Adding a property is a type revision, and so a Request. A type may allow open, untyped key-value pairs (for example for data imported from another system), but rules and verification never depend on them.

**Tags** are concepts, not strings. A tag has an identity, a description, an owner, an optional namespace and an optional broader tag. This gives:

- **Meaning in one place.** What a tag means is written on the tag itself.
- **Hierarchy.** A search for `compliance` also finds entities tagged `pci` when `pci` is narrower than `compliance`.
- **Synonyms.** Variants such as `pci`, `PCI-DSS` and `card-data` resolve to one concept.
- **Lifecycle.** A tag can be deprecated and point to its replacement.
- **Behaviour.** Rules can apply to everything carrying a tag: tagging a service `pci` can require a security review.

**Tagging is an event.** Adding or removing a tag creates or ends a `tagged` relation, so it is known who tagged what, when and why, and past classifications stay queryable. A tag proposed by an agent is *proposed* until an authorized actor approves it, and rules treat it as uncertain until then.

**Derived tags** are given by rules rather than by hand. They appear while their condition holds and disappear when it stops holding, like derived issues.

**Namespaces** (`team:payments`, `security:pci`) group tags. A namespace can be declared single-valued: an entity then carries at most one tag from it, and the tag behaves like a property while keeping a tag's description, hierarchy and rules.

### 4.13 Personal data and erasure

Data protection law gives people a right to have their personal data erased, and retention rules require it after a period. An append-only history must still allow that.

- **Classification.** Fields that hold personal data are marked as personal.
- **Separate store.** Values of personal fields are not written into event payloads. They live in a personal data store, encrypted with one key per data subject, and events hold only a reference.
- **Erasure is an event.** Erasing destroys the data subject's key (crypto-shredding). The facts stay, such as "an application was rejected on this date by this panel"; the person behind them can no longer be identified. Every reference then resolves to an *erased* marker.
- **Retention is a requirement.** "Erase a rejected candidate's data 180 days after the decision" is a standing requirement like any other, checked and reported.

### 4.14 Visibility

Permission to act and permission to read are separate.

- **Read permission.** A type, or a single field, may be visible only to certain roles. By default everything is visible to every actor who may act on the entity.
- **Sealed events.** An event type can be sealed until a condition holds: interview scorecards until the reader has submitted their own, supplier quotes until the deadline. The event is recorded at once, so its valid and recorded times stay honest; only its payload is hidden.
- **Reads are recorded.** Reading sealed or restricted data is itself an event, so who saw what, and when, can be audited.

### 4.15 Modules and meaning

The same word means different things in different parts of an organization: a *customer* in sales is not a *customer* in support, an *account* in finance is not an *account* in IT. Domain-driven design calls each area with its own consistent language a bounded context.

- **A module is a bounded context.** It is a Component that groups definitions and owns their names. Within it, every name has one meaning, written down as a Concept.
- **Qualified names.** A name is unique only within its module; across modules it is qualified (`sales.Customer`, `support.Customer`). Two modules may use the same word for different things without conflict.
- **Correspondence is explicit.** How a term of one module relates to a term of another is knowledge, recorded as a `corresponds_to` relation with a kind (same, narrower, broader, overlapping, different) and a reason. The model never assumes that equal words mean equal things.
- **Ownership.** A module has an owner. Changes to its definitions, including parts added from other modules, need the owner's approval. Internal definitions are not visible outside the module.
- **Names change.** Because identity does not depend on the name (section 3), a term can be renamed or moved to another module without losing its history.

### 4.16 Merging and splitting

Structures do not only change; they join and divide. Teams merge, a department is split in two, a company acquires another or spins one off, two customer records turn out to be the same customer.

- **Identities.** An `IdentitiesMerged` event declares that two or more entities are one from a valid time on; an `IdentitySplit` event divides one entity into several, saying which part of its relations and future events goes where. Earlier events keep the identities they were recorded with, so history is never rewritten: the state before the merge shows two, after it shows one, and both views are exact.
- **Definitions.** A type, a field or a state may be merged from several earlier ones (a sales *customer* and a billing *account* become one *client*) or split from one by a condition (*customer* becomes *lead* and *client* by contract status). Instances follow by migration.
- **Modules.** A module can be renamed, merged from several modules or split into several. Its definitions move with their identities, so references keep resolving and ownership passes to the new owner by an event.
- **Organizations.** A merger of companies is the same thing at a larger scale. The acquired organization's model comes in as modules of its own, with its full history and its own epochs. Correspondences between the two vocabularies are recorded with `corresponds_to`, matching records are merged by identity events (an agent may propose matches; they stay proposed until approved), and conflicts between the two rule sets surface as Issues. A spin-off is the reverse: a split of modules, actors and components, after which each side carries on with the shared history up to the split.
- **Seeing any moment.** Because every merge and split is an event with a valid time and a recorded time, the question "what did the organization, its processes and its vocabulary look like on 1 March last year, as we knew it then?" has one exact answer.

## 5. Axioms

Everything in Morphaion can change over time, including its own axioms. They come in two kinds:

- **Kernel (K).** The few rules that make change recordable at all. Without them, a change to anything, an axiom included, could not be traced. They change only by starting a new epoch (5.1).
- **Policy (P).** Defaults that the model ships with, written as ordinary rules in the `morphaion` module. An organization may change them through a request, like any other definition; the history keeps which version was in force when.

1. (K) Every event has **exactly one** actor and two timestamps.
2. (K) State changes only through events. Events are never deleted. Personal data they reference may be erased, leaving a marker (4.13).
3. (K) An event may have **several** causes.
4. (K) An event group is applied entirely or not at all.
5. (K) Every instance has exactly one type and one type version.
6. (P) Changing a type is a Request and carries a migration requirement for open instances.
7. (P) A Request cannot be completed until all its completion requirements are satisfied with evidence.
8. (P) Only an actor with permission may perform a lifecycle transition, or read restricted or sealed data. Permission may come through a valid delegation.
9. (P) **Collective decisions** are derived from individual events and a consensus requirement. The decision event belongs to the collective actor; its causes are the individual votes.
10. (P) If referenced knowledge changes, the requirement is re-evaluated.
11. (P) A violated standing requirement is an Issue.
12. (P) Knowledge produced by an agent stays *proposed* until an authorized actor approves it.
13. (P) An assignment beyond an actor's capacity is an Issue.
14. (P) An outcome requirement never blocks completion. It is evaluated in its window after the request is done; a missed outcome is an Issue. It contradicts an assumption only when the request named how the assumption is tested and no confounder was recorded; otherwise the assumption is inconclusive.
15. (K) A definition's identity never depends on its name. A rename is an event; references made under an old name resolve to the same definition.
16. (K) Identities may be merged or split by an event with a valid time. Events recorded before keep their original identities; the state at any moment reflects the identities valid at that moment.
17. (K) Events are totally ordered by valid time, causal rank, recorded time and ID. Two events that set the same value at the same valid time without one causing the other are a conflict, reported as an Issue, never resolved silently.
18. (P) An invariant is checked when events are committed. An event group that would break it is rejected, and nothing of it is recorded.

### 5.1 How the model itself changes

- **Policies are versioned rules.** Changing a policy axiom is a type-change request on the `morphaion` module, approved by its owner (for example a model governance board), with a plan and, where needed, a migration. Every derivation is evaluated with the policy versions that were valid at the time it concerns, so past decisions are judged by the rules of their time, not by today's.
- **The kernel changes by epochs.** A new epoch is a new version of the kernel. Every event records the epoch it was written under. Opening an epoch requires a translation of earlier history into the new kernel, checked with the tools of the old one; replay reads each event under its own epoch. Nothing already recorded is rewritten.
- **The language changes by versions.** Morph files name the language version they are written in, and the compiler reads every supported version.
- **Why keep a kernel at all.** A system that can change every rule needs at least one fixed way to record the change, in the same way a constitution can be amended, but only through its own amendment procedure. The kernel is that procedure, and it is deliberately small.

## 6. Patterns

Patterns are what people use. Each compiles to core concepts.

| Pattern | In the core |
|---|---|
| Approval flow | Lifecycle transition + approver role + human-approval requirement |
| SLA and escalation | Time requirement + Issue on breach + time-triggered transition |
| Four eyes | Approval from two distinct actors + same-actor exclusion |
| Periodic work | Time trigger + Request type |
| Handover | Responsibility relation changed by an event + knowledge-transfer requirement |
| Consensus decision | Request + consensus requirement + individual vote events + collective actor |
| Delegation | `delegates` relation with a validity interval and a scope + limiting rules (6.2) |
| Waiver | Decision scoped to one instance and one requirement + approver + expiry (6.3) |
| Precedence | Ranks and ordering principles over rules + consistency check + defeated status (6.4) |
| Value from outside | Observed or computed metric, or evidence, recorded as an event from a declared source (6.5) |

### 6.1 Consensus

A decision by several actors is not one event with many actors. It is:

1. a **proposal**, which is a Request,
2. one `VoteCast` event per actor (yes / no / abstain, with rationale),
3. a **consensus requirement**: unanimity, majority, k-of-n, weighted, veto, four eyes, or lazy consensus (no objection within a time window),
4. a derived **decision event** owned by the collective actor, whose causes are the votes.

```prolog
approvals(P, N) :- N = count{A : vote(_, A, yes, P), member(A, board(P))}.
vetoed(P)       :- vote(_, A, no, P), has_veto(A, P).
accepted(P)     :- approvals(P, N), quorum(P, K), N >= K, not vetoed(P).
```

Mixed human and agent boards are allowed. Agent votes can be advisory or weighted lower, and a rule can require at least one human approval.

### 6.2 Delegation

An actor hands their authority to another for a period: the CFO on leave names a deputy for two weeks.

- A `DelegationGranted` event creates a `delegates` relation from the delegator to the deputy, with a validity interval and a scope (which permissions, up to which limit). `DelegationRevoked` ends it early.
- Permission checks follow valid delegations. Every action taken under a delegation records it among its causes, so "approved by the deputy on behalf of the CFO" is explicit.
- Standard rules limit it: no delegation to oneself, none to the requester of the matter at hand, none beyond the delegator's own limit, and no chains unless allowed.

### 6.3 Waivers

A requirement does not apply to one instance, by exception: an internal candidate skips the second interview.

- A requirement says whether it can be waived and by whom.
- A waiver is a Decision: the requirement, the instance, the reason, the approver and an expiry. It is knowledge, so it is reviewable like any other.
- Waived requirements are not satisfied, they are waived. Reports and compliance checks show them separately, so exceptions stay visible instead of disappearing into the numbers.

### 6.4 Consistency and precedence

Rules come from many places: laws, standards, company policy, team practice. Some of them cannot hold at the same time: one statute says personal data is kept at least ten years, another says it is deleted after five at most.

- **Consistency is checked.** For every type, `morph check` asks whether the rules that apply to it can hold together, in every situation where they all apply. A group that cannot is a *conflict*. The rules that cause it (a minimal unsatisfiable core) are named, so the conflict is never "somewhere in the model". See [`semantics.md`](semantics.md), section 2.4.
- **Precedence resolves a conflict.** A *precedence* declares how rules of one domain outrank each other: by **rank** (a constitution over a statute over a regulation; company policy over team practice), then, where ranks are equal, by **specificity** (a rule with a narrower scope over a general one), then by **recency** (the rule adopted later over the earlier one). A rule may also name the rules it **prevails over** directly ("notwithstanding section 4").
- **The losing rule is defeated, not deleted.** Where a conflict is resolved, the rule that loses is *defeated* for the instances the conflict concerns: it is not enforced there, and it is reported as defeated, never as satisfied, like a waiver. Everywhere else it still applies.
- **An unresolved conflict is an Issue.** If precedence cannot order the rules of a conflict, the conflict is an Issue whose causes are those rules. Nothing is resolved silently.
- **A conflict does not block recording.** Rules from outside (laws, standards, contracts) may truly contradict each other, and the model must be able to say so. `morph check` and `morph plan` report conflicts; they do not refuse them.
- **Changes show their conflicts.** `morph plan` runs the check on the proposed model, so a change lists the conflicts it adds and removes before it is approved.
- **A norm is a constraint on state.** Obligation, prohibition and permission (the deontic triple) need no construct of their own. A norm constrains what can be said about an entity (4.12): a property (`retention <= 5y`), a tag, a relation (`holds(Certificate_X)`), or an event (`report within 72h`). An obligation is a requirement; a prohibition is a requirement or an invariant that the constrained state does not hold. Whom a norm addresses is a relation too: the actor who plays the role the rule names.
- **A permission is a state the rules must leave room for.** A legal permission ("foreign nurses may work in public hospitals") grants no access, unlike `has_permission` (axiom 8), which says who may perform a transition. It says that a state is legitimate. A `permit` clause on a rule is checked like a requirement for consistency, and never enforced on the state: if no state allows the permitted one together with the other rules that apply, the permission and those rules are a conflict, with a minimal core and precedence as above. A permission that prevails defeats the rules that forbid its state; one that loses is defeated itself. See [`semantics.md`](semantics.md), section 2.4.

### 6.5 Values from outside

The model computes only what stays decidable: linear arithmetic, aggregates and stratified Datalog. Much of what rules need is none of these: a clinical formula, a probability, a rating, a reaction rate, a position on a pitch, whether a circuit forwards correctly, the shape of a product. Such a value is never computed by the model. It enters as a recorded value from a declared source, and rules check what is recorded. There are three forms:

| Form | What it is | Example |
|---|---|---|
| **Observed metric** | A measurement of the world through an observation port | heart rate, error rate, units shipped |
| **Computed metric** | A named, versioned function of the entity's own values, supplied by an adapter | body surface area from weight and height, an Elo rating change, a post-test probability |
| **Evidence** | A verdict of an outside tool or person about an artefact, recorded against a requirement | a formal proof that the RTL forwards, CAD measurements, an offside call |

An adapter that decides what happens next, such as a simulator choosing the next collision, is not a value source but an actor: it records events, under the same rules as any other actor.

- **Declared.** A computed metric names its port, its function, its inputs (fields or paths of the entity) and its unit, and may declare a range. A rule can only refer to a declared metric.
- **Recorded, never recomputed.** Each value is an event that carries the inputs as read, the function and its version, and the result. Replay reads the recorded value, so history stays exact even after the function changes.
- **Stale is unknown.** When an input changes after a value was computed, the value is stale. Rules that use it are *unknown* (semantics 2.1) until the adapter records a new one.
- **Opaque in the consistency check.** A metric is a variable inside its declared range. The check stays decidable and sound, but may report a conflict that no real value reaches; such a conflict names the metric, so a reader can judge it.
- **Numbers become states by thresholds.** A rule compares a metric with a constant, and a derivation may map ranges to a discrete state, such as a probability to a degree of belief. Degrees and assumption states stay discrete.

See [`semantics.md`](semantics.md), section 2.5.

## 7. Derivations (Datalog sketch)

```prolog
% Status of a request at time T: the latest transition
status(R, S, T) :- transition(E, R, S, T1), T1 =< T, not later_transition(R, T1, T).

% A request is blocked while a completion requirement lacks evidence and is not waived
blocked(R, Q)   :- required_by(Q, R), completion_requirement(Q),
                   not satisfied_with_evidence(Q, R), not valid_waiver(Q, R).
can_complete(R) :- request(R), not blocked(R, _).

% Derived issue: a standing rule is violated
issue(Q, C) :- standing(Q), applies_to(Q, C), not holds(Q, C).

% Impact analysis: transitive dependency
impacted(R, C) :- affects(R, C).
impacted(R, C) :- impacted(R, C2), depends_on(C, C2).

% Conflict between active requests
conflict(R1, R2) :- impacted(R1, C), impacted(R2, C), R1 != R2, active(R1), active(R2).

% A changed rule invalidates the evidence that relied on it
needs_review(Q) :- enforces(Q, K), changed_after(K, last_evidence(Q)).

% Outcomes: measured after completion; what they mean for assumptions
missed_outcome(R, Q) :- expects(R, Q), window_closed(Q, R), not held_in_window(Q, R).
contradicted(K)      :- assumes(R, K), missed_outcome(R, Q), tested_against(K, _),
                        not confounder_in_window(Q, R).
inconclusive(K)      :- assumes(R, K), missed_outcome(R, _), not contradicted(K).
supported(K)         :- assumes(R, K), expects(R, _), window_closed(_, R),
                        not missed_outcome(R, _).

% Permission, directly or through a valid delegation
may(A, P, T)         :- granted(A, P, T).
may(A, P, T)         :- delegates(D, A, Scope, From, To), From =< T, T < To, covers(Scope, P), may(D, P, T).

% Precedence: conflict(G) and member(R, G) come from the consistency check (6.4),
% prevails(R1, R2) from ranks, specificity, recency and explicit `prevails over`.
defeated(R, I)       :- member(R, G), member(R2, G), applies(R2, I), applies(R, I),
                        conflict(G), prevails(R2, R).
unresolved(G)        :- conflict(G), member(R, G), member(R2, G), R != R2,
                        not prevails(R, R2), not prevails(R2, R).

% Differentials: competing assumptions on one request (4.3)
ruled_out(C)         :- finding(F, C, rules_out), approved(F).
open_candidate(G, C) :- candidate(G, C), not ruled_out(C), not rejected(G, C).
rejected(G, C)       :- exclusive(G), chosen(G, C2), candidate(G, C), C != C2.
exhausted(G)         :- differential(G), not chosen(G, _), not has_open(G).
has_open(G)          :- open_candidate(G, _).

% Beliefs (4.3): the latest belief of a holder about a statement, as of T
believes(A, S, D, T)  :- belief(E, A, S, D, T1), T1 =< T, not later_belief(A, S, T1, T).
mistaken(A, S, T)     :- believes(A, S, D, T), D in {certain, likely}, held_false(S, T).
mistaken(A, S, T)     :- believes(A, S, disbelieved, T), held_true(S, T).
insincere(E)          :- asserted(E, A, S, T), believes(A, S, D, T), D in {doubtful, disbelieved}.

% Waived requirements are reported apart from satisfied ones
waived(Q, I)         :- waiver(W, Q, I), approved(W), not expired(W).

% Aggregate in a lower stratum: money already committed on a cost center
committed(C, S)      :- S = sum{A : cost_center(R, C), amount(R, A), active(R)}.
over_budget(R)       :- cost_center(R, C), amount(R, A), committed(C, S), budget(C, B), A + S > B.
```

## 8. Mathematical grounding

| Part | Structure |
|---|---|
| State | Typed, labeled graph; the schema is a category |
| Change | Graph transformations; fold over an event sequence |
| Time | Bitemporal indexing |
| Requirement | Predicates with linear arithmetic (decidable, checked by SMT); temporal logic (LTL) for durations |
| Aggregates | Stratified Datalog with aggregation: an aggregate only reads lower strata, so evaluation still ends in one fixed point |
| Lifecycle | Guarded state machine; Petri nets for BPMN |
| Impact and conflict | Transitive closure; set intersection |
| Consistency of rules | Satisfiability of the rules' conditions in linear arithmetic (an ∃∀ problem, decidable); minimal unsatisfiable cores name the cause |
| Precedence | Defeasible reasoning: a rule is defeated when a conflicting rule prevails; stratified, because conflicts and precedence are computed before rules are applied |
| Derivations | Stratified Datalog: each stratum reaches its least fixed point (for monotone rules, by Knaster–Tarski); the program as a whole has one perfect model. Kept up to date incrementally, with retraction when new facts arrive |
| Concurrency | Invariants checked at commit with optimistic concurrency on their consistency boundary |
| Evolution of the model | Each event is interpreted in the theory (kernel epoch and policy versions) valid when it was recorded; an epoch change is a translation between theories |
| Confidence | Provenance semirings |
| Beliefs | A relation indexed by holder and time, folded from events; no inference over nested beliefs ("A believes that B believes") |

## 9. Architecture: ports and adapters

```
            [Agents (MCP)]   [Human UI]
                    \           /
 [Code analysis] ── ┌───────────────────────┐ ── [Event store]
 [BPMN/ArchiMate] ──│ CORE                  │ ── [Graph store]
 [Code hosts]     ──│ Entity, Relation,     │ ── [Rule engine (Datalog)]
 [ERP / SAP]      ──│ Event + type system   │ ── [Notifications]
 [Monitoring]     ──└───────────────────────┘ ── [Write-back]
                               |
                    [Verification: tests, metrics, approval]
```

Verification is itself a port. The core only asks "is this requirement satisfied?". A test runner, a metrics query or a manager's approval answers. Adding a new kind of verification never touches the core.

This is also the go-to-market shape: Morphaion sits **on top of** existing tools (code hosts, ERP and CRM systems, task trackers) as adapters and unifies them in one model.

## 10. Prior art and what is new

| Concept | Prior art | Difference |
|---|---|---|
| Actor | REA Agent, DEMO actor role | Humans and agents under one concept, with permission and capacity |
| Component | REA Resource, ArchiMate | Software and business components in one graph |
| Request + Lifecycle | DEMO transaction pattern, CMMN case | Change and operation are one concept; changing a type is a Request |
| Requirement | CMMN sentry, TOVE constraints | Explicit link between a rule and its verification |
| Knowledge | TOVE, ontologies | Source and confidence for agent-produced knowledge |
| Issue | Process mining, partly | Derived from requirement violations; observed issues turn into knowledge |
| Event, Time, State | REA, event sourcing | Bitemporal, atomic change sets, multiple causes |

The main contributions: one model for change **and** operation, a model that can change itself (types are entities), and first-class agents with managed knowledge confidence.

Further reading: McCarthy (1982) *The REA Accounting Model*; Dietz (2006) *Enterprise Ontology*; Fox and Grüninger (1998) *Enterprise Modelling*; OMG CMMN 1.1; The Open Group ArchiMate.
