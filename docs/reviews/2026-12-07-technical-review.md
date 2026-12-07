# Technical review, 7 December 2026

An outside technical review of specification version 0.1 and its examples. It was a static review: no parser, model checker or process engine was run, and the expected results in the examples are not experimental results. This page summarizes its findings and records how each was resolved, so that every later decision can be traced to the finding behind it.

## Summary of the review

The review found the three primitives a strong base and the evolutionary meta-model the main point of difference. It rated the examples well, in particular the link between releases and incidents and the standard, interpretation and practice layers of the ISO/IEC 27001 example. Its main message: before adding features, fix the mathematical meaning of the ones that exist, then build a parser and automatic tests.

Its research question, which this project adopts: *can the structure, behaviour, changes, goals, outcomes and evolution of a system be modelled consistently and verifiably with only three primitives?*

## Findings and resolutions

| Priority | Finding | Resolution |
|---|---|---|
| P0 | **Outcome and causality.** Refuting an assumption whenever an outcome is missed is too strong; outside factors move measures too. | Assumptions are *untested*, *supported*, *contradicted* or *inconclusive*. A miss contradicts only with a stated comparison (`tested against baseline` or `control(…)`) and no recorded confounder. Axiom 14, the derivation rules and the white paper were corrected. [`semantics.md`](../semantics.md) section 5. |
| P0 | **Event order and replay.** The fold needs an order; events with the same valid time can make the result ambiguous; retroactive corrections were undefined. | Total order by valid time, causal rank, recorded time and ID (axiom 17); conflicts at the same valid time are reported, never resolved silently; event groups are visible as a whole; corrections re-derive facts but never undo actions, raising an invalidated-transition issue instead. [`semantics.md`](../semantics.md) section 1. |
| P0 | **Axioms and Datalog disagree.** `blocked` ignored outcome requirements and waivers; unknown information and the closed-world assumption were not addressed. | `blocked` now covers only completion requirements without evidence and without a valid waiver. Requirements are *satisfied*, *violated*, *unknown* or *waived*; unknown is not violated; the world is closed only for facts derived from recorded events. [`semantics.md`](../semantics.md) section 2. |
| P0 | **Fixed point and decidability.** Rules with negation are not monotone; retraction of derived facts and the separate guarantees of each layer were not stated. | Stratified semantics with one perfect model and incremental maintenance with retraction; the white paper's Knaster–Tarski sentence was corrected. A table says which guarantee comes from which layer and what it does not cover. [`semantics.md`](../semantics.md) sections 2.3 and 6. |
| P0 | **Concurrency.** Two approvals of 7,000 € and 6,000 € against a 10,000 € budget each pass alone; Datalog gives no transaction isolation. | Preventive `invariant`s, checked at commit with optimistic concurrency on their consistency boundary, next to detective rules; budget is taken by reservation events (axiom 18). [`semantics.md`](../semantics.md) section 3. |
| P0 | **Process results and lifecycles.** The relation between a process ending and its request's lifecycle was unclear. | A process runs `for` one type with a lifecycle, usually a request type; steps declare their transitions with `moves a -> b`; `end <state>` names a terminal state of that lifecycle, checked by `morph check`; a subject that ends some other way ends its process instance. [`semantics.md`](../semantics.md) section 4. |
| P1 | **Parser and automatic tests.** | Planned next in the roadmap. |
| P1 | **Second sufficiency round** with competency questions, expected answers and failure cases. | Planned, using the review's nine scenarios (below). |
| P2 | **Executable ISO/IEC 27001 checker.** | Planned after the parser. |

### Risks in the examples

| Example | Risk | Resolution |
|---|---|---|
| Release | Widening when the time runs out even if no metrics arrived | A `HealthConfirmed` event is required before each widening; without it the release rolls back |
| Release | Rollback and lifecycle unrelated | `process ReleaseTrain v1 for Release`; `end rolled_back` and `end done` are terminal states of the release |
| Hiring | The window never opens if the first scorecard never arrives | The window opens at the scheduled interview time and closes after five days at the latest; an empty window ends as `stalled` |
| Hiring | Rejection and withdrawal not terminal | Terminal states `rejected`, `declined`, `expired`, `withdrawn` and `stalled`; retention applies to all of them and counts from entering the terminal state |
| Purchase | Parallel orders can overspend the budget | `invariant WithinBudget` on the cost center, with `BudgetReserved` events |
| Purchase | Four eyes could be met by a different approval than the one that counts | Each tier rule requires its own approval to come from someone other than the requester |
| Incident | Every incident appeared to have a causing release | `caused_by` is a set: none, one or several |
| Incident | No defined flow after the escalation timeout | Escalation, then a major incident sub-process, written out explicitly |

### Smaller points

- **Division.** A constant divided by a variable is not linear. A divisor must now be a constant.
- **Reserved words in paths.** Reserved words cannot appear in names or paths; the one example that used `request` as a step name was renamed.

## Second sufficiency round: scenarios proposed by the review

| Scenario | What it tests |
|---|---|
| Bank transfer | Atomicity and a monetary invariant |
| Production line | Resource consumption and capacity |
| Company merger | Identity merge and split, conflicting meanings |
| Accounting correction | Bitemporal replay |
| Natural disaster | Change without a request |
| Scientific experiment | Hypothesis, evidence and uncertainty |
| Auction | Concurrency and time |
| Subscription | Long-running processes and open lifecycles |
| Strategic goal | Several requests contributing to one outcome |

For each: competency questions, the expected answers, and the cases that should fail.

## Scores given by the review

Subjective, on a scale of 10, before and after the changes reviewed: vision 9 → 9, primitive design 9 → 9, ontological consistency 6 → 7.5, mathematical maturity 5 → 6.5, extensibility 9 → 9, originality 8 → 8.5, documentation 8 → 9, research potential 9 → 9. The resolutions above target ontological consistency and mathematical maturity.
