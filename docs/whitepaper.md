# Morphaion: a unified model for changing systems

*Form, change, relation, evolution, time.* White paper, version 0.1, December 2026

## Abstract

Software, business processes and organizations never stop changing, yet they are described in fragments: code, process diagrams, ERP settings, documents, task trackers. Morphaion brings them into one formal model of what exists, why it exists and how it changes over time. People and AI agents work in the same model: agents get the full context they need, every change is governed by explicit rules and approvals, and the effect of a change can be checked before it is made.

The model rests on three primitives (entity, relation, event), a type system in which types are themselves entities, and a standard library of eleven concepts: actor, component, knowledge, request, requirement, issue, event, relation, lifecycle, time and state. These form one loop: a gap becomes an intent, actors produce events, the state changes, requirements are checked, and what was learned becomes knowledge.

The model treats change and day-to-day operation as the same thing, can change its own definitions, and gives agents a first-class place with managed confidence in what they produce. This paper proposes the model, places it next to prior work (REA, DEMO, TOVE, CMMN, ArchiMate) and invites feedback before implementation.

## 1. The problem

Every organization is a system that keeps changing: its software, its processes, its rules and its people. Yet nothing describes that system as a whole. Its parts are scattered across tools that each see one slice: code in repositories, processes in diagrams or ERP configuration, rules in policy documents, decisions in meetings and chat, work in task trackers. None of them records why the system is the way it is, and none can say what a change will affect before it is made.

This was tolerable while people carried the missing context in their heads. It breaks down as AI agents take on real work, in four ways.

- **Change is fast and continuous.** Agents change code, configuration and process steps in minutes. A description of the system that is updated by hand, after the fact, is out of date before anyone reads it.
- **Context matters more than status.** An agent needs to know which parts of the system a change touches, which rules apply, what was decided before and why. Today this lives, if anywhere, as free text spread across tools and people.
- **Done must be verifiable.** Rules and acceptance criteria written in prose cannot be checked by a machine. Agents need conditions they can run: tests, contracts, measurements, explicit approvals.
- **Knowledge decays.** Every change collects the same context again from scratch, and what is learned along the way is lost when the work ends.

Existing approaches each cover one part. Enterprise architecture models describe structure, but not how it changes over time. Process engines run processes, but do not reason about the software and rules behind them. Task trackers coordinate handovers between people. Vendors are adding agents to each of these tools, yet each tool still sees only its own slice. The missing piece is one shared, living and formal model of the system and its change: one that agents and people read and write together, and that can be checked mathematically.

## 2. The idea: one model for the system and its change

Morphaion describes any changing system in one sentence:

> Everything is a typed entity, connected to others, changing over time through events produced by actors.

A software release, an insurance claim, a hiring process and a regulatory change all fit that sentence. What differs is the types involved, not the shape of the model. Domain-driven design gave us a way to model the domain of a business. Morphaion models how that domain changes over time.

The model rests on five pillars, named after the Greek words that inspired its name (*morphē*, form, and *aiōn*, age):

| Pillar | Greek | Meaning in the model |
| --- | --- | --- |
| Form | *eidos* | Types: what kinds of things exist and how they may behave |
| Change | *metabolē* | Requests and events: intent, and the facts that realize it |
| Relation | *schesis* | Typed links: structure, flow, responsibility, justification |
| Evolution | *exelixis* | Versioned types and accumulated knowledge |
| Time | *chronos* | Every fact placed on two time axes, so any past state can be rebuilt |

Four principles follow from them.

1. **Type and instance.** Every entity has a type, and types are entities too. Changing a process definition is therefore an ordinary request, tracked like any other.
2. **Immutability.** Nothing is overwritten or deleted. A correction is a new event, so history is never lost.
3. **Two layers.** Agents and rule engines work with a small, exact core. People work with familiar patterns, such as an approval flow or an SLA, that compile down to it.
4. **Everything changes, and every moment can be seen.** Types, names, modules, organizations and even the model's own rules have a history. They merge, split and are renamed, and the whole picture can be rebuilt for any moment, as it was known at any moment.

## 3. The model

Morphaion has three layers: a core of three primitives, a standard library of eleven concepts built on them, and patterns that people use day to day.

### 3.1 Three primitives

- **Entity:** an identity with a type. Its attributes are not stored; they are derived from the events that concern it.
- **Relation:** a typed, directed link between two entities. Relations are created and ended by events, so every link has a period in which it held.
- **Event:** the only immutable record. Each event has exactly one actor, the entities it affects, a payload, the list of events that caused it, and two timestamps: when it was true in the world and when the system learned it. Personal data is not written into events but referenced from them, so it can be erased when the law requires it while the history stays intact.

On top sits a small type system. `Type` is an entity whose type is itself. A type defines its attributes, which relations it may have, which events may happen to it and its lifecycle. Types are defined and revised through events, so every definition is versioned. The system starts from a seed of three things (the `Type` type, the `Actor` type and one system actor); everything else, including the standard library, is loaded as data.

### 3.2 Eleven standard concepts

| Concept | Role | What it captures |
| --- | --- | --- |
| Actor | Entity type | Humans, agents, systems and collectives (a board, a team), with permissions and capacity |
| Component | Entity type | What is worked on: services, modules, process steps, roles, stock, documents |
| Knowledge | Entity type | Concepts, rules and decisions, each with a source and a confidence: proposed, approved or retired |
| Request | Entity type | An intent to bring the system to a state; covers changes (a feature) and operations (an order, a claim) |
| Requirement | Entity type | A verifiable condition: a completion criterion of a request, an outcome measured after it, or a standing rule on components |
| Issue | Entity type or derived | A gap: observed and reported, or derived from a violated requirement |
| Event | Primitive | The facts that change state, including votes, approvals and evidence |
| Relation | Primitive | Structure, flow, responsibility (RACI), justification, type and version links |
| Lifecycle | Part of a type | Allowed states and transitions, each guarded by requirements and permitted to roles |
| Time | Dimension | Valid time and recorded time; calendars, clocks that run and stop on events, and periodic triggers |
| State | Derived | A snapshot computed from events, for any moment, as known at any moment |

Many ideas that look like separate concepts reduce to these. Evidence is an event. An assumption is unapproved knowledge. An open question is an issue. A deadline or a budget is a requirement. A goal is the top of a request hierarchy, and its requirements are outcomes. Competing explanations, such as candidate diagnoses or candidate root causes of an incident, are a differential: a group of assumptions on one request, settled by findings and a choice. What one actor holds true is a belief, recorded apart from what the actor says and from what the organization holds, so a mistaken or insincere statement can be told from a fact.

### 3.3 One loop

Every process in Morphaion runs the same loop. A gap is noticed (an issue). Someone forms an intent to close it (a request). Actors, human or agent, produce events. The state changes. Requirements are evaluated: either the request completes, or a new issue appears. After completion, the intended outcome is measured: did the change have the effect it was made for? The answer bears on the assumptions the request rested on: it supports them, contradicts them, or, when outside factors may have moved the measure, leaves them inconclusive. What was learned is written back as knowledge, first as *proposed*, then *approved* by someone with the authority to do so.

This separates output from outcome. Completion requirements ask whether the work was done right; outcome requirements ask whether it was the right work. A request can pass every test and still miss its goal, and the model makes that visible instead of closing the loop at *Done*.

```mermaid
flowchart LR
    I["Issue<br/><small>a gap</small>"] --> R["Request<br/><small>an intent</small>"]
    R --> E["Events<br/><small>by actors</small>"]
    E --> S["State<br/><small>derived</small>"]
    S --> C{"Requirements<br/>met?"}
    C -- "no: a new issue" --> I
    C -- yes --> D["Request completes"]
    D --> O{"Outcome<br/>achieved?"}
    O -- "no: a missed outcome" --> I
    O -- yes --> K["Knowledge<br/><small>assumption supported</small>"]
```

A failed check loops back as a new issue. A missed outcome does too, and puts the assumption behind the request in question; an achieved one supports it and leaves knowledge for the next request.

## 4. Worked examples

Four scenarios from different worlds show the same concepts at work. They are illustrations of the model, not reports of a running system.

### 4.1 A software change

A team adds bulk payments to a payment service.

- **Request:** "Support bulk payments", a child of the goal "Reduce manual finance work". It `affects` the payment service component.
- **Impact:** the component graph shows that the ledger and the notification service depend on the payment service. Both are marked as indirectly affected before any code is written.
- **Knowledge:** the rule "a payment over the daily limit needs a second approval" applies to the payment service. The request inherits a requirement that enforces it.
- **Requirements:** the test suite passes, the API contract is unchanged for existing clients, and the limit rule holds. Each is checked by its own verifier.
- **Actors:** an agent writes the change and records test evidence. A human reviewer approves. The request can only reach *Done* when every requirement has evidence.
- **Outcome:** the request expects manual payment work to fall below 20 hours a week within 90 days, and rests on the assumption that most of that work is single payments entered one by one. Ninety days after release the measure is checked. If it is missed, an issue opens even though every test passed. Because the request said the assumption would be tested against the previous quarter, and no outside factor was recorded, the assumption is contradicted; had an outage or a change in payment volume been recorded in the window, it would be inconclusive instead.
- **Learning:** the agent notices that refunds follow a different limit. It records this as *proposed* knowledge; a domain expert approves it, and the next change touching refunds sees it.

### 4.2 An insurance claim process

The same concepts describe operations. The claim process is a component (a process definition) whose steps are child components linked by flow relations.

- Each claim is a **request**, an instance of the type "Claim notification", bound to version 3 of the process.
- The rule "claims above 10,000 need an expert assessment" is **knowledge**; its executable form is a **requirement** that guards the branch in the flow.
- A standing requirement says no claim may wait more than 48 hours without an owner. When it is violated, an **issue** appears on its own and triggers escalation.
- The business decides to add a fraud check step. That is a **request to change the type**. It carries a migration requirement: claims already open finish on version 3, new ones start on version 4. Changing the process and running it use the same model.

### 4.3 A consensus decision

An architecture board of three people and one review agent must approve a move from synchronous to asynchronous messaging.

- The proposal is a **request**. Each member casts a vote as a separate **event**, with a rationale and a timestamp.
- The board's rule, at least three approvals and no veto from the security lead, is a **requirement**. Agent votes are advisory, and at least one human approval is required.
- When the requirement is met, the decision event is produced by the board as a **collective actor**, and its causes point to the individual votes.
- The decision becomes **knowledge** of the *decision* kind, linked to the components it affects. A year later, anyone can ask why messaging is asynchronous, who decided, and what they knew at the time.

### 4.4 Compliance with a standard

An organization wants to know where its processes fall short of an information security standard such as ISO/IEC 27001.

- The standard is written once as a library of **requirements**, each pointing to its clause. The text of the standard is not needed, only its clause numbers.
- The organization's reading of each clause is **knowledge**: a concrete rule that says which requirement it satisfies, or a decision that the requirement does not apply, with a reason.
- Its processes are **components**, and each step says which rule it implements and which **evidence event** it records.
- Comparing the two models is a formal check. Each requirement is proven, refuted with a concrete counterexample (a branch that skips an access review, a requester who can approve their own request), missing evidence, uncovered, excluded, or left to a named person's judgement.
- Because changing a process is a **request**, the same check runs before the change is applied. Because every event has two timestamps, an auditor can ask whether the organization was compliant on the audit date, as known on that date.

A worked version is in the specification repository under `examples/iso27001`.

## 5. Architecture

An implementation of Morphaion follows a ports-and-adapters (hexagonal) design. The core knows only the three primitives, the type system and the derivation rules. Everything else connects through a port.

```mermaid
flowchart LR
    subgraph Driving ports
        A["Actors<br/><small>people, agents (MCP)</small>"]
        D["Discovery<br/><small>code, BPMN, ERP</small>"]
        O["Observation<br/><small>errors, metrics</small>"]
    end
    Core["Core<br/>Entity, Relation, Event<br/>Type system<br/>Derivation rules"]
    subgraph Driven ports
        S["Storage<br/><small>event log, graph</small>"]
        R["Rule engine<br/><small>Datalog derivations</small>"]
        W["Write-back<br/><small>Code hosts, ERP, CRM</small>"]
    end
    V["Verification<br/><small>tests, metrics, approvals</small>"]
    A --> Core
    D --> Core
    O --> Core
    Core --> S
    Core --> R
    Core --> W
    Core --> V
```

Every outside system is an adapter on a port; replacing one never changes the core.

- **Actor port:** people through a user interface, agents through the Model Context Protocol (MCP). Which model or agent framework is used does not matter to the core.
- **Discovery port:** components and relations are extracted from code, BPMN process models, ArchiMate models or an ERP system.
- **Observation port:** error reports, metrics and complaints enter as observed issues.
- **Storage port:** an append-only event store and a graph projection. A relational database is enough to start.
- **Rule port:** a Datalog-style engine derives status, impact, conflicts and violated rules, incrementally.
- **Verification port:** each kind of requirement check (a test runner, a metric query, a contract check, a human approval) is an adapter. Adding a new kind never changes the core.
- **Write-back port:** results flow back to the tools where the work happens: code hosts, ERP and CRM systems, task trackers.

The last point shapes adoption. Morphaion is meant to sit on top of the tools an organization already has, not to replace them. Existing trackers and systems of record become adapters. The core adds what they lack: one model of components, knowledge and change, with time and causality intact.

## 6. Prior art and what is new

Morphaion stands on decades of enterprise modelling. Its pieces are not new; their combination, and its purpose, are.

| Work | What it contributes | Where Morphaion differs |
| --- | --- | --- |
| REA, McCarthy (1982) | Resources, events and agents as the basis of economic records | Adds knowledge, requirements and intent; covers change as well as transactions |
| DEMO / Enterprise Ontology, Dietz | A universal transaction pattern: request, promise, execute, declare, accept | Keeps the pattern as a lifecycle, adds versioned types and agent-produced knowledge |
| TOVE, Fox and Grüninger | A formal, axiomatized enterprise ontology answering competency questions | Same aim of answerable questions; adds bitemporal time and agents as actors |
| CMMN | Cases, milestones and sentries (entry and exit criteria) | Generalizes sentries to requirements that also hold as standing rules |
| ArchiMate | Layered relations between business, application and technology | Uses its relation types as a reference, but keeps the model live and event-driven instead of drawn |
| Event sourcing, bitemporal databases | State as a fold over immutable events, two time axes | Applies them to the model of the organization itself, not one application |

Three contributions stand out.

1. **Change and operation in one model.** Changing a process and running it are the same concept (a request), so the effect of a change on work in flight is explicit.
2. **A model that can change itself.** Types are entities with versions, names can change without losing identity, and even most of the model's own axioms are versioned rules. Redefining a process, renaming a concept or changing a policy of the model is tracked, reviewed and reversible like any other change, and the past stays judged by the rules of its time.
3. **Agents as first-class actors.** Agents act under the same rules as people, and what they produce enters as *proposed* knowledge until someone with authority approves it. This addresses a risk earlier work did not face: a model slowly polluted by confident but wrong machine output.

## 7. Roadmap and invitation

This paper proposes a model; it does not yet prove one. The next steps aim to test it before building on it.

**Open questions**

- Should components be declared by hand, extracted from code and process models, or both?
- How much of the request lifecycle can teams customize before agents lose predictability?
- Which first domain proves the most: software change, or the bridge between business processes and the software that runs them?
- Can a plain relational store carry the event log and graph projection at realistic scale?

**Evaluation plan**

1. **Sufficiency test:** model five to ten real processes from different fields (a software release, an order, hiring, a budget approval, an incident, an audit, a supplier selection) and record every gap.
2. **Competency questions:** list the questions the model must answer, then check each against the formal rules. Examples: which open requests are affected if this rule changes? Which active requests conflict? Why was this decision made, by whom, and based on what knowledge? What did the system look like on a given date, as known at another date?
3. **Prototype:** an open-source core in Go with the primitives, the type system, the state fold, a small rule engine and one MCP adapter.
4. **Agent study:** compare agents working with and without the model's context on the same tasks, measured by first-pass acceptance of their changes.

**How to contribute**

The specification and the core live in the open at github.com/morphaion. Counter-examples are the most valuable feedback: a process that does not fit, a question the model cannot answer, or a place where an existing standard already solves the problem better.

## Appendix A. Formal definitions and axioms

**State.** At any moment the system is a typed, labelled graph G = (V, E, τ), where V are entities, E ⊆ V × L × V are labelled relations and τ maps each entity to its type. A schema (the type graph) fixes which labels may connect which types.

**Events and time.** Each event e carries a valid time v(e) and a recorded time r(e). The state valid at v, as known at r, is a fold over the events visible at that point:

```math
G(v, r) = \mathrm{fold}\big(\mathrm{apply},\ G_0,\ \{\, e \mid v(e) \le v \ \wedge\ r(e) \le r \,\}\big)
```

**Requirements.** A requirement is a predicate c on the state, evaluated to *satisfied*, *violated* or *unknown* (not enough information). It may also be *waived* for one instance, or *defeated*: when two rules cannot hold together, a declared precedence (rank, then specificity, then recency) says which prevails, and the other is defeated where they conflict, reported apart and never counted as satisfied. A request R is complete at time t when every completion requirement bound to it is satisfied with evidence, validly waived, or defeated:

```math
\mathrm{Complete}(R, t) \iff \forall c \in \mathrm{Req}_{\mathrm{completion}}(R):\ \big(c(G(t)) = \top \wedge \exists\, \mathrm{evidence}(c, t)\big) \ \vee\ \mathrm{waived}(c, R, t)\ \vee\ \mathrm{defeated}(c, R, t)
```

Requirements over a duration ("below 1% for seven days") are expressed in linear temporal logic.

**Outcomes.** An outcome requirement o of a request R is not part of Complete(R, t). It is evaluated over a window w after the completion time t_R, and its result is attached to the assumptions K(R) the request rests on:

```math
\mathrm{Achieved}(o, R) \iff \exists\, t \in [\,t_R,\ t_R + w\,]:\ o(G(t)) = \top
```

If Achieved(o, R) is false when the window closes, a missed-outcome issue is derived. An assumption k in K(R) becomes *contradicted* only if the request named how k is tested and no confounder was recorded in the window; otherwise it becomes *inconclusive*. If every outcome is achieved, k is *supported*, which is consistency with the evidence, not proof.

**Axioms.** Axioms 1–5, 15, 16 and 17 form the kernel: what change itself needs in order to be recorded. They change only by opening a new epoch of the model, with a translation of earlier history. The others are policies, written as rules in the model, that an organization may change through a request.

1. Every event has exactly one actor and both timestamps.
2. State changes only through events; events are never deleted or modified. Personal data they reference may be erased, leaving a marker.
3. An event may have several causes.
4. An event group is applied entirely or not at all.
5. Every instance has exactly one type and one type version.
6. Changing a type is a request and carries a migration requirement for open instances.
7. A request cannot complete until all its completion requirements are satisfied with evidence.
8. Only an actor with permission may perform a lifecycle transition, or read restricted or sealed data. Permission may come through a valid delegation.
9. A collective decision is derived from individual events and a consensus requirement; it belongs to the collective actor and its causes are the individual votes.
10. If knowledge referenced by a requirement changes, the requirement is re-evaluated.
11. A violated standing requirement is an issue.
12. Knowledge produced by an agent stays proposed until an authorized actor approves it.
13. An assignment beyond an actor's capacity is an issue.
14. An outcome requirement never blocks completion; a missed outcome is an issue, and it contradicts an assumption only when the request said how the assumption is tested and no confounder was recorded.
15. A definition's identity never depends on its name; a rename is an event, and references under an old name resolve to the same definition.
16. Identities may be merged or split by an event with a valid time; earlier events keep their original identities, so the state at any moment reflects the identities valid then.
17. Events are totally ordered by valid time, causal rank, recorded time and ID; two events that set the same value at the same valid time without one causing the other are a conflict, reported as an issue.
18. An invariant is checked when events are committed; an event group that would break it is rejected.

## Appendix B. Derivation rules

Everything that is not an event is derived. The rules below, in Datalog notation, show the main derivations. The rules are stratified: a rule may negate or aggregate a relation only once that relation is fully computed in a lower stratum. Each stratum then reaches its least fixed point, the program as a whole has one result (its perfect model), and an engine can maintain it incrementally, retracting derived facts when new events make them false. The full semantics, including event order, retroactive corrections and concurrency, is in the specification's `semantics.md`.

```prolog
% Status of a request at time T: its latest transition
status(R, S, T)  :- transition(E, R, S, T1), T1 =< T, not later_transition(R, T1, T).

% A request is blocked while a bound requirement is unsatisfied
blocked(R, Q)    :- required_by(Q, R), completion_requirement(Q),
                    not satisfied_with_evidence(Q, R), not valid_waiver(Q, R).
can_complete(R)  :- request(R), not blocked(R, _).

% Derived issue: a standing rule is violated
issue(Q, C)      :- standing(Q), applies_to(Q, C), not holds(Q, C).

% Impact: transitive dependency
impacted(R, C)   :- affects(R, C).
impacted(R, C)   :- impacted(R, C2), depends_on(C, C2).

% Conflict between active requests touching the same component
conflict(R1, R2) :- impacted(R1, C), impacted(R2, C), R1 != R2, active(R1), active(R2).

% A changed rule invalidates the evidence that relied on it
needs_review(Q)  :- enforces(Q, K), changed_after(K, last_evidence(Q)).

% Consensus: k approvals and no veto
accepted(P)      :- approvals(P, N), quorum(P, K), N >= K, not vetoed(P).

% Precedence: a rule in a conflict is defeated where a conflicting rule prevails
defeated(Q, I)   :- member(Q, G), member(Q2, G), conflict(G), applies(Q, I), applies(Q2, I), prevails(Q2, Q).

% Beliefs: an actor's latest belief, and where it differs from the model or from what it said
believes(A, S, D, T) :- belief(E, A, S, D, T1), T1 =< T, not later_belief(A, S, T1, T).
mistaken(A, S, T)    :- believes(A, S, D, T), D in {certain, likely}, held_false(S, T).
insincere(E)         :- asserted(E, A, S, T), believes(A, S, D, T), D in {doubtful, disbelieved}.
```

Confidence in derived facts can be carried along with them using provenance semirings, so a conclusion drawn from one approved rule and one proposed rule is marked as less certain than one drawn from approved rules only.

## References

1. McCarthy, W. E. (1982). The REA Accounting Model: A Generalized Framework for Accounting Systems in a Shared Data Environment. *The Accounting Review*, 57(3), 554–578.
2. Geerts, G. L., & McCarthy, W. E. (2002). An Ontological Analysis of the Primitives of the Extended-REA Enterprise Information Architecture. *International Journal of Accounting Information Systems*, 3, 1–16.
3. Dietz, J. L. G. (2006). *Enterprise Ontology: Theory and Methodology*. Springer.
4. Poletaeva, T., Guizzardi, G., Almeida, J. P. A., & Abdulrab, H. (2017). Revisiting the DEMO Transaction Pattern with the Unified Foundational Ontology (UFO).
5. Fox, M. S., & Grüninger, M. (1998). Enterprise Modeling. *AI Magazine*, 19(3), 109–121.
6. Guizzardi, G. (2005). *Ontological Foundations for Structural Conceptual Models*. PhD thesis, University of Twente.
7. Object Management Group. *Case Management Model and Notation (CMMN)*, version 1.1.
8. The Open Group. *ArchiMate Specification*.
9. Evans, E. (2003). *Domain-Driven Design: Tackling Complexity in the Heart of Software*. Addison-Wesley.
10. Cockburn, A. (2005). *Hexagonal Architecture (Ports and Adapters)*.
11. Snodgrass, R. T. (1999). *Developing Time-Oriented Database Applications in SQL*. Morgan Kaufmann.
12. Ceri, S., Gottlob, G., & Tanca, L. (1989). What You Always Wanted to Know About Datalog (and Never Dared to Ask). *IEEE Transactions on Knowledge and Data Engineering*, 1(1), 146–166.
13. Green, T. J., Karvounarakis, G., & Tannen, V. (2007). Provenance Semirings. *Proceedings of the 26th ACM Symposium on Principles of Database Systems (PODS)*.
