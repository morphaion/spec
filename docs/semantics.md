# Semantics

Version 0.1, draft. This document fixes what the model and the Morph language *mean* where [`model.md`](model.md) and [`language.md`](language.md) leave room for more than one reading. It answers the first technical review ([`reviews/2026-12-07-technical-review.md`](reviews/2026-12-07-technical-review.md)).

Morphaion is not yet a formally verified model. It is a model designed to be verified. Each section below says what is defined, and the last section says which guarantee comes from which layer.

## 1. Events: order, groups and replay

### 1.1 Order

State is a fold over events, and a fold needs an order. Events are ordered by the key

```
order(e) = ( v(e), causal rank of e, r(e), id(e) )
```

- **v(e)** is the valid time: when the fact was true in the world.
- **Causal rank** puts every event after its causes. Causes form a directed acyclic graph; an event whose causes would create a cycle is rejected when it is recorded.
- **r(e)** is the recorded time: when the system learned the fact.
- **id(e)** breaks any remaining tie, so the order is total and the same history always replays to the same state.

The state valid at *v*, as known at *r*, is

```
G(v, r) = fold( apply, G₀, sort_by(order, { e | v(e) ≤ v ∧ r(e) ≤ r }) )
```

Two constraints keep causality honest: a cause is recorded no later than its effect, r(cause) ≤ r(effect), and an event that reacts to another may not be valid before it, v(cause) ≤ v(effect).

### 1.2 Conflicts at the same valid time

If two events with the same valid time set the same attribute of the same entity to different values, and neither is a cause of the other, the order key still produces a result, but the model does not pretend it is meaningful. The pair is reported as a **conflict issue**, with both events, until an actor resolves it with a new event. Conflicts are never resolved silently by "last writer wins".

### 1.3 Event groups

An event group is applied entirely or not at all (axiom 4). All its events carry the same recorded time, and a query at any recorded time sees either the whole group or none of it. Within a group, events are ordered by the same key.

### 1.4 Retroactive corrections

A correction is an ordinary event with an earlier valid time, recorded later: "the payment was actually received on Monday, not Wednesday". Nothing is rewritten.

- Every query with r ≥ r(correction) sees the corrected history; queries with an earlier r see what was known then. Both answers are exact.
- Derived facts (statuses, issues, impact) are re-derived for the affected valid-time range.
- **Actions are not undone automatically.** If an actor performed a lifecycle transition whose guard no longer holds under the corrected history, the transition stays recorded and an **invalidated-transition issue** is raised. What to do about it, compensate or accept, is a decision, made by a request.
- `morph render --at v --as-known-at r` and a diff between two recorded times show exactly what a correction changed.

### 1.5 Clocks

A clock measures how long something has been going on, counting only the time it runs.

- **State.** For one entity, a clock is *running* or *stopped* at each moment. Its `runs on`, `stops on` and `resets on` events decide which, taken in the event order of 1.1: at a moment τ, the clock is running if the last of its start or stop events at or before τ is a start. A clock that has had none of them is in its declared initial state.
- **Elapsed time.** The elapsed time of clock *k* on entity *i* between moments *a* and *b* is the length of the moments in [*a*, *b*] where *k* runs, minus those before the last reset, and, if the clock names a calendar, counting only the moments inside it:
  > elapsed(k, i, a, b) = | { τ ∈ [max(a, last_reset(k, i, b)), b] : running(k, i, τ) ∧ τ ∈ calendar(k) } |
- **Deadlines.** `within d on k of x` holds if the condition becomes true before elapsed(k, i, x, ·) reaches *d*. While the clock is stopped, the deadline does not come nearer: a paused SLA is not violated, and the requirement stays *unknown* if it has neither held nor run out.
- **Derived, not stored.** Elapsed time is a fold over events like any other state. A retroactive stop event (a whistle recorded late, a customer reply dated earlier) moves the deadline, and derived issues are re-derived for the affected range (1.4).
- **Decidable.** Elapsed time is piecewise linear in time, and a deadline is the first moment it reaches a constant, so conditions on clocks stay inside linear arithmetic.
- **Timers on clocks.** A process timer may run on a clock (`after 45m on GameClock`). Because a clock can stop forever, such a timer is not a guaranteed trigger: `morph check` accepts it as the only way out of a wait or window only if a wall-clock timer competes with it.

### 1.6 Durations

A duration is written in fixed units (`ms`, `s`, `m`, `h`, `d`, `w`), in calendar units (`mo`, `y`), or both (`1y6mo`, `2h30m`).

- **Fixed units** have one length: a day is 24 hours of elapsed time, a week seven days. In a calendar (`within 2d in BusinessDays`) they count only the time the calendar covers.
- **Calendar units** have none: a month is 28 to 31 days, a year 365 or 366. Added to a moment, they move it on the calendar: `t + 1mo` is the same day of the next month, or its last day if that month is shorter (31 January + 1mo = 28 or 29 February), and `t + 1y` the same date a year later (29 February + 1y = 28 February). The months are added first, then the fixed part.
- **Value.** A duration is a pair (*months*, *fixed length*), with `y` = 12 `mo`. Sums and multiples by a constant work on each part, so they stay linear.
- **Windows.** `t in last d before e` holds when the moment `t` lies in the `d` before the moment `e` (default: now); `d` is a duration and both ends are fixed when the check runs. Calendar units move the window's start by the calendar, as `t + 1mo` does.
- **Comparison.** Two durations whose parts are of one sort (both calendar, or both fixed) are compared by their parts: `retention >= 10y` and `retention <= 5y` are 120 ≤ *months* ≤ 60, a conflict the check of 2.4 finds. A comparison that mixes the sorts (`10y` against `3650d`) is decided at the moment the duration starts from, when there is one; without one it holds only if it holds from every start, and is otherwise unknown.

## 2. Evaluation

### 2.1 Three values for requirements

A requirement on an instance is in one of three states, plus two for exceptions:

| Status | Meaning |
|---|---|
| **Satisfied** | The condition holds and the evidence it asks for is recorded |
| **Violated** | The condition is known not to hold |
| **Unknown** | There is not enough information: no evidence yet, an adapter has not answered, a measurement is missing |
| **Waived** | A valid waiver (a Decision with an approver and an expiry) applies to this instance |
| **Defeated** | The requirement conflicts with another rule that prevails over it for this instance (section 2.4) |

Unknown is not the same as violated. The model uses a closed world only for facts it derives from its own events ("no `Approved` event exists"); it uses an open world for what lies outside ("the test suite has not reported"). A rule that needs an outside verification stays unknown until it is answered.

### 2.2 When a request is complete

```prolog
blocked(R, Q)   :- required_by(Q, R), completion_requirement(Q),
                   not satisfied_with_evidence(Q, R), not valid_waiver(Q, R).
can_complete(R) :- request(R), not blocked(R, _).
```

Only completion requirements block. Standing requirements raise issues; outcome requirements are evaluated after completion (section 5). Unknown blocks, because completion needs evidence (axiom 7).

### 2.3 Derived facts: stratification and retraction

Rules with negation and aggregation are not monotone, so a plain least fixed point does not describe them. Morph rules are evaluated under **stratified semantics**:

- The rules are split into strata so that a rule may use the negation or an aggregate of a relation only if that relation is fully computed in a lower stratum. `morph check` rejects rule sets that cannot be stratified.
- Each stratum is evaluated to its least fixed point in turn. The result is the unique *perfect model* of the program.
- The domain is finite: values come from recorded events, declared constants and aggregates over finite sets. No rule invents new entities, so evaluation terminates.
- **New information can retract derived facts.** An issue derived from a violated requirement disappears when the violation ends; an approval that arrives can unblock a request. Derived facts are kept up to date incrementally, with retraction (for example by delete-and-rederive or differential dataflow). A derived fact is not an event; only what someone does about it is recorded.

### 2.4 Consistency of rules and precedence

**What a conflict is.** Take the rules that apply to one type: those declared on it, on its supertypes, and on tags it can carry. Each rule *r* has a condition *when_r* and a requirement *require_r*. Split the fields they use in two: the **situation** *c*, every field that appears in some `when`, and the **rest** *s*. A group *G* of rules is a conflict when

> there is a situation in which all of them apply, and in that situation no state meets all of them:
> ∃c. ⋀_{r∈G} when_r(c) ∧ ¬∃s. ⋀_{r∈G} require_r(c, s)

The retention example has no `when`; the group {retention ≥ 10y, retention ≤ 5y} has no state at all, so it is a conflict for every public body. A rule that only applies to critical services cannot conflict with one that only applies to internal ones, because no situation makes both apply.

**How it is decided.** Conditions are linear arithmetic over integers and decimals, with enumerations and booleans. That fragment admits quantifier elimination, so the ∃∀ question is decidable and an SMT solver answers it. The solver sits behind the verification port, like every other checker.

**Relations in the fragment.** A rule may name a relation of its subject: `holds(Certificate_X)`, `employer is PublicBody`, `works_as(Nurse)`. Seen from the subject, a relation to one fixed entity or one fixed type is a boolean, and the type of the single entity a relation points to is an enumeration, so the check needs no new theory. A rule on another type that reaches the subject through a relation path of fixed length, each step to a single entity (`holder.nationality` on a certificate), applies to the subject too, with the path's fields as variables. Certificate X's invariant `holder.nationality = valdorian` becomes, for a citizen *c*, `holds_X(c) → nationality(c) = valdorian`.

**Permissions.** A rule with `permit φ when w` adds a requirement φ under the condition *w*, for this check only. It is never enforced on the state. A group *G* that contains a permission is a conflict by the definition above. The indirect conflict in the constitution case is one:

> ∃c. foreign(c) ∧ nurse(c) ∧ employer_public(c) ∧ ¬∃s. holds_X(c, s) ∧ (holds_X(c, s) → valdorian(c))

The permission (HealthAct s11), the classification of public nurses (s7), the obligation to hold X (CivilServiceAct s2) and the invariant on X (CertificateAct s3) are its minimal core. Precedence then applies as for any conflict: a prevailing permission defeats the rules that forbid its state for the instances concerned; a permission that is prevailed over is defeated itself.

**Which rules are named.** For a conflict, the check reports a **minimal** unsatisfiable core: a set of rules that conflicts, and from which no rule can be removed without the conflict going away. A solver's core is reduced by deletion (drop one rule, check again), which is cheap because conflicting groups are small. A conflict may have more than one minimal core; each is reported.

**What is not checked.** Rules that depend on a human judgement, an outside verifier, a temporal operator (`within`, `for`), an aggregate, or a quantifier over an unbounded set of related entities ("every subcontractor of every supplier") are outside the fragment. They are listed as *not checked for consistency*, never as consistent.

**Precedence.** A precedence is a strict partial order *prevails* over rules, built from, in this order:

1. an explicit `prevails over` on a rule,
2. **rank**: a higher rank prevails over a lower one,
3. **specificity**, between rules of equal rank: *r₁* is more specific than *r₂* when its scope is a subtype or carries a narrower tag, or when its `when` implies *r₂*'s and not the other way round (decided by the same solver),
4. **recency**, between rules of equal rank that neither is more specific: the rule whose current version was adopted later prevails.

The first principle that orders two rules decides; later ones are not consulted. A precedence declares which of 2 to 4 it uses and in which order, since domains differ.

**Resolving a conflict.** For a minimal core *G* and an instance *i* where all of *G* apply: if one rule of *G* is prevailed over by another rule of *G*, the weakest such rules are defeated for *i*, and the rest is checked again. If the remaining rules still conflict and nothing orders them, the conflict is unresolved. Because conflicts and precedence are computed from definitions, before any rule is applied to the state, *defeated* sits in a lower stratum than requirement status, and evaluation stays stratified (2.3).

**Reporting.** A resolved conflict is reported with its resolution; the defeated rule shows as *defeated* on each instance it concerns. An unresolved conflict is an Issue whose causes are the rules of its core. Neither blocks `morph apply`: the model records what the rules say, including that they contradict.

### 2.5 Values from outside

Some values are not computed by the model: non-linear formulas, probabilities, geometry, results of outside tools (model 6.5). They are recorded values from declared sources.

- **Recording.** A computed metric *m* on an entity *e* is a function *f* of declared inputs *x₁ … xₙ* (fields or fixed-length paths of *e*). Its adapter records `MetricComputed(m, e, f, version, inputs, value)`, with the valid time of the latest input it read. The fold reads the latest such event in the order of 1.1. It never calls *f*, so replay is exact and deterministic.
- **Staleness.** The value of *m* on *e* at *t* is *current* when the inputs recorded with it equal the inputs at *t*, and *stale* otherwise. A stale or missing value is unknown, so a rule that needs it is unknown (2.1), never violated. A change of an input asks the adapter for a new value; a retroactive correction of an input makes the values computed from it stale over the corrected range, like any derived fact (1.4).
- **In the consistency check.** A metric is a fresh variable, bounded by its declared range if it has one. A constant times a metric is linear, so `dose_mg <= 100 * bsa` stays inside the fragment of 2.4. A product of two metrics, or of a metric and a field, does not; it is declared as one computed metric instead. Because the variable is free within its range, the check is sound but may report conflicts that real values of *f* never reach; a conflict that involves a metric says so.
- **Thresholds.** A derivation may map ranges of a metric to a finite set of states (`likely when posterior >= 0.7`). Numbers then enter Datalog only through comparisons with constants.
- **Evidence and outside actors.** A verdict from an outside tool is evidence for a requirement, verified through the verification port as before. An adapter that decides what happens next records events as an actor. Neither adds anything to the evaluation.

## 3. Consistency under concurrency

Datalog decides what follows from a state. It does not decide which of two simultaneous changes may happen. Two purchase requests of 7,000 € and 6,000 € against a budget of 10,000 € each pass a check on the same state; together they overspend by 3,000 €. Morph therefore distinguishes two kinds of rule:

| Kind | Written as | Checked | When violated |
|---|---|---|---|
| **Invariant** (preventive) | `invariant … { require … }` | At commit, atomically with the events that could break it | The event group is rejected; nothing is recorded |
| **Rule** (detective) | `rule … { require … }` | After the fact, continuously | An issue is raised |

How invariants are enforced:

- An invariant names, through what it reads, its **consistency boundary**: the entities whose state it depends on.
- Committing an event group that touches the boundary uses optimistic concurrency: the group carries the versions of the entities it read, and the store rejects it if any of them changed in between. The writer re-reads and retries.
- Scarce resources (budget, stock, capacity) are taken by **reservation events** in the same group as the action that needs them (`BudgetReserved` with the approval). The invariant is written over reservations, so it is checked on one boundary, the cost center, not on every open request.
- `morph check` warns when an invariant's boundary is large, because a wide boundary serializes much of the system.

## 4. Process instances, results and lifecycles

- A process runs **for** a subject: one type with a lifecycle, usually a request type (`process ReleaseTrain v1 for Release`), sometimes an issue (`for Incident`). Each run is a process instance bound to one subject instance and to the process version it started on. A process without `for` has no subject, and its `end` names are results of the instance only.
- A lifecycle declares states only: `lifecycle a, b, c`, the first being the initial state. Every allowed step is a `transition`, declared by the subject's type. A transition whose source is a set (`[a, b]`), a wildcard (`*`) or an exclusion (`not [a, b]`) stands for one transition per source state of the target's lifecycle, never the target itself. A state with no transition leaving it, after this expansion, is terminal. Every state a transition, an `else`, a `moves` or an `end` names must be declared, so a misspelled state fails `morph check`.
- Steps change the subject only through events. A step that performs a lifecycle transition says so with `moves a -> b`, which must name a declared transition; the transition is an event caused by the step's completion. Transitions can also happen by reaction (`transition a -> b on Event`, or `on A or B` for whichever comes first). A completed transition into state `s` of type `T` is the event `T.s`, so other transitions can react to it.
- `end <state>` finishes the instance and moves the subject into that terminal state of its lifecycle, or leaves it there if it is already in it. From the `moves` clauses and the declared reactions, `morph check` knows in which states each `end` can be reached, and proves that the transition to the end state is allowed from each of them. Terminal alternatives such as `rolled_back` or `rejected` are listed in the lifecycle like any other state and reached by a transition.
- If the subject reaches a terminal state some other way, for example a candidate withdraws while the process waits for an offer answer, the process instance ends with that state and its remaining branches are withdrawn.
- The process instance and the subject have separate histories: the marking of the net (which steps are active) and the lifecycle state (where the request stands). An ended instance leaves no active steps.

### 4.1 Durable transitions

A transition that waits for an event (`completes on`) or for work (`does`, a step or a sub-process) is durable.

- **Two events.** It is recorded as `T.s.started`, then either `T.s` (completed) or `T.s.aborted`. When start and completion land in one event group it is synchronous; otherwise it is in flight between them.
- **The subject stays where it was.** While a transition is in flight, the lifecycle state is still the source state; the state carries an in-flight marker that names the transition. A query at any moment therefore says where the subject stood and what was under way, never a state it had not yet reached.
- **Checks at three moments.** `requires` and `when` are evaluated against the state when the start is committed; if one is violated or unknown, the start is rejected. Invariants are checked at every commit, as always (section 3). `holds` is evaluated after every commit that touches what it reads, until the transition completes; the first commit after which it is violated causes the abort, recorded with that commit's events as its causes. An unknown `holds` does not abort; it raises an issue.
- **It always ends.** A durable transition has `within`. It aborts when the limit passes (a `TimerFired` event, so replay aborts it at the same point), when `holds` fails, or when its `does` work fails. On abort the subject moves to the `else` state, or stays in the source state; work already done outside the system is undone by its compensating steps.
- **One at a time.** A lifecycle has at most one transition in flight. A start of another transition of the same lifecycle is rejected while one is in flight, by optimistic concurrency on the subject (section 3). A process `end` is the exception: it aborts the transition in flight, with the end as its cause, before it moves the subject.
- **Reactions.** `started`, completed and aborted are event types like any other. They are nodes of the reaction graph, which must stay acyclic (section 6).

### 4.2 Nested states and `previous`

- **A tree of states.** A state may hold sub-states, at any depth; names are unique across the lifecycle. The recorded state is always a leaf, and the entity is also in every ancestor of that leaf. `status = s` holds when `s` is the leaf or one of its ancestors.
- **Entering and leaving.** A transition into a state with sub-states enters its first sub-state, down to a leaf. A transition whose source is a state applies in every leaf below it. A leaf is terminal when no transition leaves it or any of its ancestors. `end` names a leaf.
- **Events.** A completed transition records `T.leaf`, and also `T.s` for every ancestor `s` that the entity entered from outside, in the same event group, so a reaction to `T.in_progress` fires once per entry and not on moves inside it.
- **`previous`.** The target `previous` is the leaf the entity was in just before it last entered the transition's source from outside. It is fixed when the transition starts. If the entity has never entered the source by a transition (it started there), the transition is not enabled. For checking, `previous` stands for one transition to each leaf from which the source can be entered, so reachability and terminal states stay decidable.
- **Refinement.** An `extend` part may give an existing state sub-states. Instances already in that state enter its first sub-state when the revision is applied, unless a `migrate` block says otherwise. A part that refines a state its module does not own may only add transitions between that state's sub-states, and may leave the state only along transitions the owner declared for the state itself; `morph check` rejects anything else. The owner's lifecycle therefore keeps its meaning for every team and agent that relies on it.
- **No parallel regions.** A state has one active sub-state at a time. Independent states are separate named lifecycles.

## 5. Outcomes and assumptions

An outcome requirement measures the effect of a request after it is done (axiom 14). Its result says something about the assumptions the request rested on, but not everything: outside factors move measures too, and a missed target does not prove that the change was useless.

An assumption is in one of four states:

| State | When |
|---|---|
| **Untested** | No outcome window that tests it has closed yet |
| **Supported** | The outcomes that test it were met |
| **Contradicted** | An outcome that tests it was missed, the request said how the assumption would be tested (against a baseline or a control), and no confounder was recorded in the window |
| **Inconclusive** | An outcome was missed but there was no comparison, or a confounder was recorded (an economic crisis, an outage, a competing change to the same measure) |

- How an assumption is tested is part of the request: `assumes "…" tested against baseline`, or `tested against control(<group>)`.
- A **confounder** is an observation, recorded as an event with its valid time and linked to the measure it affects. Anyone, including an agent, can propose one; it counts once approved.
- Supported is not proof either. The model records that the evidence is consistent with the assumption, nothing more. It never asserts that one request caused a result.
- A missed outcome is always an issue (a missed-outcome issue), whatever it means for the assumption.

### 5.1 Differentials: competing assumptions

Sometimes the question is not whether one assumption holds, but which of several does: which condition causes the symptoms, which change caused the outage. A differential is a group of candidate assumptions on one request.

| Step | Recorded as | Effect |
|---|---|---|
| A candidate is named | the declaration, or a `CandidateAdded` event at run time | It is *open* |
| A finding supports a candidate | a `Finding` event with `supports`, linked to the evidence (a lab result, a log) | Recorded; the candidate stays open. Support is not proof |
| A finding rules a candidate out | a `Finding` event with `rules_out` | Once approved, the candidate is *ruled out* |
| An authorized actor chooses a candidate | a `CandidateChosen` decision, with the findings as causes | The candidate is *chosen*. In an **exclusive** differential, every other candidate becomes *rejected*, with the decision as cause |

- **Exclusive or not.** In an exclusive differential at most one candidate explains the case (one diagnosis for the symptoms). A non-exclusive one allows several (two conditions at once, several contributing causes of an incident); each is chosen or ruled out on its own.
- **Exhausted.** When no candidate is chosen and none is open, the differential is exhausted: a missing-knowledge Issue that asks for a new candidate.
- **Findings are like confounders.** Anyone, including an agent, can record a finding; a finding that rules something out counts once it is approved. Agent findings stay proposed (axiom 12).
- **Chosen is not proven.** Choosing records a decision and its grounds, as *supported* does for a single assumption. A choice can be revised: a later `CandidateChosen` supersedes the earlier one, and both stay in history.
- **Outcomes still apply.** A treatment or fix that rests on the chosen candidate names it in `assumes`; when its outcome is missed, the chosen candidate moves as in section 5, and the differential reopens with the remaining candidates.

### 5.2 Beliefs and assertions

A fact in the model is what the organization holds true: approved knowledge, recorded events, a chosen candidate. A belief is what one actor holds true. The two are kept apart, because actors can be wrong, can hold views nobody else has seen, and can say things they do not believe.

| Recorded as | Meaning |
|---|---|
| `BeliefStated` (holder, statement, degree, grounds) | The holder holds the statement to the given degree. Recorded by the holder, or by another actor as an attribution (`attributed by`), which names who claims to know it |
| `Asserted` (actor, statement) | The actor stated it: in a meeting, a report, a paper, a scene. An assertion says nothing about belief |

- **Degrees.** *certain*, *likely*, *suspected*, *doubtful*, *disbelieved*: an ordered scale, not a probability. A probability, where one is needed, comes from an adapter as a computed metric, and thresholds map it to a degree (2.5).
- **Current belief.** The holder's belief about a statement at time *t* is the latest `BeliefStated` for that pair at or before *t*, in the event order of 1.1. A retroactive attribution ("she suspected it since Monday") is an ordinary late event.
- **Mistaken.** A belief is *mistaken* at *t* when its holder is *certain* or *likely* of a statement the model holds false at *t*, or disbelieves one it holds true. This is relative to what the model holds, never to an outside truth: when the model's own view changes, which beliefs count as mistaken changes with it.
- **Insincere.** An assertion is *insincere* when its actor, at its valid time, is recorded as *doubtful* of the statement or *disbelieving* it. Only recorded beliefs count: an assertion with no belief recorded behind it is simply an assertion.
- **Grounds.** A belief may name what it rests on (findings, events, other beliefs). When a ground is ruled out or retracted, the belief is flagged for review, as evidence that relied on a changed rule is (`needs_review`, model 7). It is not changed: only its holder changes it.
- **Visibility.** A belief is visible to its holder and, by default, to nobody else. `visible to` widens it. Attributions follow the visibility of the attributing event. Reading another actor's beliefs is recorded like any restricted read (axiom 8).
- **Agents.** An agent's working assumptions are recorded as its beliefs. They never count as the organization's knowledge on their own: turning one into knowledge is a `KnowledgeProposed` event that an authorized actor approves (axiom 12). So the record shows both what the agent assumed while it worked and what the organization accepted.
- **No nested reasoning.** "The inspector believes that Petra believes …" can be recorded as a statement about a belief, but the model does not reason over it. Beliefs are a relation indexed by holder and time, evaluated in stratified Datalog like any other.

## 6. Which guarantee comes from where

Each layer gives its own guarantees. A guarantee in one layer does not carry over to another.

| Layer | Guarantee | Why it holds | What it does not cover |
|---|---|---|---|
| Expressions | Every expression terminates | No recursion, no user-defined functions; built-ins are total | Calls to outside adapters |
| Arithmetic | Conditions are decidable | Linear arithmetic over integers and decimals (a divisor is always a constant); decided by SMT | Multiplication of two variables, which the language does not allow |
| Derivations | A unique result, reached in finite time | Stratified Datalog over a finite domain; aggregates only over lower strata | How fast it is on large models |
| Rules | Every conflict among checkable rules is found and named by a minimal core; a resolved one names its winner (2.4) | Decidable fragment, quantifier elimination, deletion-based core minimization | Rules outside the fragment (judgement, temporal, aggregates), which are listed as not checked |
| Clocks | A deadline on a stopped clock never passes; a late stop moves it | Elapsed time is a fold over ordered events, piecewise linear (1.5) | A clock that never runs again; timers on it need a wall-clock competitor |
| Beliefs | Every belief has one holder, one degree at each moment, and its grounds; mistaken and insincere are derived, never asserted | Beliefs are events folded per holder (5.2) | Whether a recorded belief is what the holder really thought; nested beliefs |
| Outside values | Replay is exact; a value is used only while its inputs are unchanged | Computed metrics are recorded with their inputs and function version, never recomputed (2.5) | Whether the outside function is correct |
| Requirements | Each has exactly one status (2.1) | Three-valued evaluation, open world for outside facts | Whether an outside verifier tells the truth |
| Processes | Soundness: every instance can end, nothing is left running | Constructs map to block-structured workflow nets, for which soundness is decidable; `first`, `collect` and `for each` are bounded | Termination of sub-processes that call each other: the call graph must be acyclic, or `morph check` rejects it |
| Transitions | Every state named is declared; a refinement never changes the owner's steps; every durable transition ends, completed or aborted; at most one is in flight per lifecycle | States are a declared finite set; `within` on every durable transition; optimistic concurrency on the subject (4.1) | Whether the outside work behind a `does` really happened as reported |
| Reactions | No endless chain of reactions | The reaction graph (event type → transition → event type) must be acyclic | Reactions to events from outside, which arrive at their own pace |
| Adapters | A call always resolves | Every `invoke` has a timeout; a timeout counts as failure and triggers compensation; outside events are applied once by ID | What the outside system did before it failed |
| Concurrency | Invariants are never broken by committed groups | Optimistic concurrency on the invariant's boundary (section 3) | Detective rules, which may be broken and then report it |
| History | Any past state can be rebuilt exactly, as known at any moment | Immutable events, total order, bitemporal fold (section 1) | Personal data that was erased; the facts remain, the content does not |
| Evolution | The past is judged by the rules of its time | Events carry their epoch; policies and types are versioned | Changes to the kernel, which need a new epoch and a translation |

## 7. Open points

- **Performance.** None of the guarantees above says anything about speed. Incremental evaluation and the size of invariant boundaries need measurement on real models.
- **Soundness beyond block structure.** If the language ever allows arbitrary jumps between steps, soundness becomes much harder to decide. The current constructs avoid that on purpose.
- **Pre-empting a transition in flight.** Today only `holds`, `within`, a failure or a process `end` stop a durable transition; an ordinary transition of the same lifecycle (a cancellation during a payout) is rejected while one is in flight. Whether a transition may declare that it pre-empts one in flight, and what that does to compensation, is open.
- **Causal evidence for outcomes.** The four assumption states are deliberately modest. Stronger causal claims (experiments, difference-in-differences) would need their own, explicit rules.
