# Sufficiency test, round 1

Version 0.1 of the model and the Morph draft, tested on four real kinds of work. The question is not whether the examples look neat, but where the model breaks.

## Method

Four processes that almost every organization runs were written in Morph, each chosen to stress a different part of the model:

| Case | File | What it stresses |
|---|---|---|
| A software release with a canary rollout | [`1-release.morph`](../examples/sufficiency/1-release.morph) | Metrics, automatic rollback, freeze periods, outcomes |
| Hiring | [`2-hiring.morph`](../examples/sufficiency/2-hiring.morph) | Panels, scoring, offers that expire, personal data |
| Purchase to pay | [`3-purchase-to-pay.morph`](../examples/sufficiency/3-purchase-to-pay.morph) | Money, limits, budgets, sealed quotes, matching documents |
| Incident management | [`4-incident.morph`](../examples/sufficiency/4-incident.morph) | Time pressure, escalation, on-call rotations, learning |

Rules of the test:

- Write each process as it is really run, not as the model would like it to be.
- Where something cannot be said, do not bend it. Mark it `GAP-n` in the file, with the syntax one would want, and record it here.
- These are typical processes written from common practice, not taken from one organization. A second round should model processes from a real organization, with the people who run them.

## Result in one paragraph

The core held. Every case was expressed with the three primitives and the eleven concepts; no new concept was needed. Nine gaps were found. Five are about what the language can say (arithmetic, metrics, calendars, flow inside branches, outcome templates), one needs a change to both the model and the language (read access), two are patterns the model is missing (delegation, waivers), and one touches an axiom (erasure of personal data). Three of them block real use: arithmetic and aggregates, erasure, and read access. The hiring case shows how much: once the gaps are taken out, it has no checkable requirement left.

## Resolution

All nine proposals were accepted on 2026-12-07 and written into the model, the language and the grammar. The four case files have been rewritten with the new constructs and contain no GAP lines any more; the findings below describe round 1 as it was.

| # | Resolved by | Where |
|---|---|---|
| 1 | Linear arithmetic (`+ - * /`, `2% of x`) and the aggregates `sum`, `count`, `min`, `max`, `avg` with `where` and `over last` | language 3, grammar A.10, model 4.5 and 8 |
| 2 | `personal` fields, stored apart and erased by crypto-shredding; axiom 2 amended | model 3, 4.13 and 5, language 3 |
| 3 | `visible to` on types and fields, `sealed until` on events; reads are recorded; axiom 8 amended | model 4.14 and 5, language 3 |
| 4 | `metric … from port(…) query … unit … every …` | language 3, model 4.5 |
| 5 | `calendar`, `schedule`, `within … in <calendar> of …`, `not in <calendar>` | language 3, model 4.1 and 4.9 |
| 6 | Delegation pattern: `delegates` relation, `DelegationGranted` events, limiting rules | model 6.2 |
| 7 | `waivable by` on requirements; waivers are Decisions reported apart | model 6.3, language 3 |
| 8 | `expects` and `assumes` on request types | language 3, model 4.5 |
| 9 | Branch blocks `{ … }` and `end <result>` | language 4.2, grammar A.7 |

## What fitted in round 1

| Need | Construct | Cases |
|---|---|---|
| Lifecycles; two independent ones on a release (approval and rollout) | `lifecycle`, named lifecycle fields | all |
| Approval limits in three tiers, four eyes | `rule … when …`, `approvals(distinct from …)` | 3 |
| Security review only for tagged components | `rule … tagged pci` | 1 |
| Automatic rollback on a bad metric | `first` with a `wait` on the breach; `on failure compensate` for failed steps | 1 |
| Panel interviews, collected until enough have arrived | `collect … close when count >= 3 or after 5d` | 2 |
| Panel decision with a veto and a human minimum | `board` | 2 |
| Offer that expires, or is accepted or declined | `first` with two waits and a timer | 2 |
| Request for quotes, lowest price wins, late quotes rejected | `collect … late reject … select min(price)` | 3 |
| Reminders when a delivery or invoice does not arrive | `wait … within … else …` | 3 |
| Payment that cannot be undone | `irreversible` | 3 |
| SLA on acknowledgement and resolution | `requirement … within 5m of opened` | 4 |
| Escalation when nobody acknowledges | `first` with a timer | 4 |
| Status page update | `invoke port(…)` | 4 |
| An incident as an observed gap, closed by work | `type Incident : Issue`, `ActionItem` requests that address it | 4 |
| One follow-up per postmortem finding | `for each … call process … async` | 4 |
| Learnings approved before they count | `rule … require approvals(…) within 5d of resolved` | 4 |
| Did the release do what it was made for? | `expects`, `assumes` | 1 |
| Incidents counted against the release that caused them | a `caused_by` field and a `derive` | 4 |

## Gaps

| # | Gap | Cases | Kind | Severity |
|---|---|---|---|---|
| 1 | Arithmetic and aggregates | 1, 2, 3, 4 | Language | Blocking |
| 2 | Erasure of personal data | 2 | Model (axiom 2) | Blocking |
| 3 | Read access and sealed information | 2, 3 | Model and language | Blocking |
| 4 | Metric declarations | 1 | Language | High |
| 5 | Calendars, freeze periods and rotations | 1, 4 | Language | High |
| 6 | Delegation of authority | 3 | Pattern | Medium |
| 7 | Waivers for a single instance | 2 | Pattern | Medium |
| 8 | Outcomes on request types | 2 | Language | Low |
| 9 | Flow inside branches, and ending a process | 1 | Language | High |

### GAP-1: arithmetic and aggregates

Found in every case: a budget check (amount ≤ budget − committed), a three-way match within 2%, partial deliveries that add up, an average interview score, mean time to recovery, a baseline comparison for a release, and split orders that together exceed a limit.

Morph has no arithmetic and no aggregates, to stay total and decidable. That was too strict: real rules are full of sums and thresholds.

**Proposal.** Add linear arithmetic (`+`, `-`, multiplication by a constant, percentages of a value) and aggregates (`sum`, `count`, `min`, `max`, `avg`) over relations and windows. Both keep the language total: aggregates are evaluated in stratified Datalog, where an aggregate may only use relations of a lower stratum, and linear arithmetic over integers and decimals is decidable by SMT solvers. What stays out is recursion through an aggregate and multiplication of two variables.

### GAP-2: erasure of personal data

A rejected candidate's personal data must be deleted after a retention period. Data protection law gives people a right to erasure. Axiom 2 says events are never deleted, and names, CVs and notes sit in event payloads.

**Proposal.** Keep the history, lose the content. Personal data is not stored in event payloads but in a separate personal data store, referenced from the event; each data subject's data is encrypted with its own key. Erasure is an event that destroys the key (crypto-shredding). The facts stay ("an application was rejected on this date by this panel"), the person behind them can no longer be identified. Axiom 2 becomes: *events are never deleted; personal data they reference may be erased, leaving a marker.* Fields are classified with a tag such as `personal`, and retention is a standing requirement.

### GAP-3: read access and sealed information

Interviewers must not see other scorecards before handing in their own. Supplier quotes must stay sealed until the deadline. Salaries, health data and incident details for security issues have similar limits.

The model controls who may act (axiom 8), not who may read.

**Proposal.** Add read permissions to the model next to action permissions, and a `sealed until <condition>` clause on event types: the event is recorded at once (so the valid and recorded times are honest), but its payload is visible only to the listed roles until the condition holds. Reads of sealed data are themselves events, so a leak can be audited.

### GAP-4: metric declarations

Requirements such as `error_rate < 0.5% for 30m` use a measurement as if it were a field. Where it comes from cannot be said.

**Proposal.** A `metric` definition that names the observation port, the query, the unit and the sampling window: `metric error_rate on Service from port(Monitoring) query "…" unit % every 1m`. Requirements then refer to declared metrics, and `morph check` can tell a typo from a real measure.

### GAP-5: calendars, freeze periods and rotations

"No deploys on Friday afternoon, on holidays or during the year-end freeze", "the on-call engineer this week", "within 2 business days". The model mentions calendars (4.9), the language has no way to declare them.

**Proposal.** Two definitions: `calendar` (working hours, holidays, freeze periods, a time zone) and `schedule` (who holds a role when, with rotations and overrides). Durations can name a calendar (`within 2d in BusinessDays`). A schedule is ordinary data underneath: each handover is an event, so "who was on call at 03:12" has an exact answer.

### GAP-6: delegation of authority

The CFO is on leave and a named deputy approves for two weeks, up to a limit.

**Proposal.** A pattern built from what exists: a `delegates` relation with a validity interval and a scope, created by an event. Permission checks follow it. Rules limit it: no delegation to oneself, to the requester, or beyond the delegator's own limit.

### GAP-7: waivers for a single instance

An internal candidate skips the second interview because the head of HR approves it for that one application.

**Proposal.** A waiver is a Decision: knowledge with a reason and an approver, scoped to one instance and one requirement or step, and with an expiry. Requirements say whether they can be waived and by whom (`waivable by role(HeadOfHR)`). The compliance check reports waived requirements separately, so exceptions stay visible instead of disappearing.

### GAP-8: outcomes on request types

Quality of hire is an outcome of every application, measured six months after the hire. `expects` can only be written on a single request.

**Proposal.** Allow `expects` and `assumes` in type definitions as templates, instantiated for each request of that type, just as requirement templates are today.

### GAP-9: flow inside branches, and ending a process

After an automatic rollback the release process should stop. In the draft it carries on into the next rollout stage, because a branch of `first` or `choose` holds a single flow: the second stage cannot be nested under `widen`, and nothing ends the process from inside a branch. `morph check` would report the rolled-back release as still rolling out, which is right about the model and wrong about the intent.

**Proposal.** Let a branch hold a block of flows (`-> { step widen …  first { … } }`) and add `end <outcome>`, which finishes the process instance with a named result (`end rolled_back`). Both map directly to workflow nets: a block is a sub-net, `end` is a transition to the final place that withdraws the other tokens, so soundness checking still applies.

## Coverage

After the fixes, hiring has a knowledge row (an assumption and the `ClearSignal` rule) and checkable requirements (retention, two interviews, the score rule). The table shows round 1.

✓ written explicitly in the case. ◦ present only implicitly (derived, or referenced without being declared). Empty: not exercised.

| Concept | Release | Hiring | Purchase | Incident |
|---|---|---|---|---|
| Actor (person, agent, board, external party) | ✓ | ✓ | ✓ | ✓ |
| Component | ✓ | ◦ | ✓ | ✓ |
| Knowledge (rule, assumption, decision) | ✓ | | ✓ | ✓ |
| Request (change and operational) | ✓ | ✓ | ✓ | ✓ |
| Requirement (completion, standing, outcome) | ✓ | | ✓ | ✓ |
| Issue (derived, observed, missed outcome) | ◦ | | | ✓ |
| Event | ✓ | ✓ | ✓ | ✓ |
| Relation | ✓ | ✓ | ✓ | ✓ |
| Lifecycle | ✓ | ✓ | ✓ | ✓ |
| Time (deadlines, windows, timers) | ✓ | ✓ | ✓ | ✓ |
| State | ◦ | ◦ | ◦ | ◦ |

Two things stand out. Hiring has no knowledge and no checkable requirement: every rule it needs (average scores, retention, sealed scorecards) is blocked by GAP-1, GAP-2 or GAP-3. And issues are rarely written down: they are mostly derived, which is intended, but round 2 should check that people can find and act on them.

## Next

1. ~~Decide GAP-1, GAP-2 and GAP-3 first.~~ Done: all nine accepted.
2. ~~Update the grammar and the model, then rewrite the four cases.~~ Done.
3. Run the four cases through a real parser once `core` has one, so the grammar is checked by a machine and not only by review.
4. Round 2: model two or three processes of a real organization together with the people who run them, and measure how long it takes and what they misread.
