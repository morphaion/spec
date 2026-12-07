# Sufficiency test, case 7: rules of a game

Draft, 2026-12-07. GAP-S1 accepted as `clock` (model 4.9, semantics 1.5); GAP-S2 accepted as a value from outside (model 6.5); S3 is open.

Football and basketball are small, closed rule systems that everyone knows: a clock, a score, a referee whose calls are facts, and video review that changes the past. They test whether the model holds for rules that are played in seconds, not weeks. Both files are simplified and paraphrased; they are not the official rulebooks.

## Files

| File | Stresses |
|---|---|
| [`football.morph`](football.morph) | Cards, substitutions, minimum players, extra time, offside, VAR |
| [`basketball.morph`](basketball.morph) | Fouls and bonus, five on court, shot clock, overtime, buzzer beaters |

## What fitted

| Need | Construct |
|---|---|
| The score | derived from goal events, never stored; a value column of a relation, `score(m, t, n)` (see chess, CH5) |
| Two yellows make a red, five fouls foul out | reactions with `count` |
| Eleven (five) players at most, five substitutions | invariants, rejected at commit |
| A sent-off player cannot return | invariant on the substitution |
| Halves, quarters, extra time, overtime | lifecycle + process |
| Bonus free throws | `derive` with an aggregate over the current quarter |
| The referee decides | the referee is the actor of the event; their call is the fact |
| VAR cancels a goal | retroactive correction: the offside is recorded later with an earlier valid time; the score re-derives; the restart becomes an `invalidated transition` Issue |

VAR is the most interesting result: the model needed nothing new to let a later decision change what counts, while keeping the cancelled goal in history.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| S1 | Clocks that run and stop on events (game clock, shot clock, added time) | Language | High, **resolved** |
| S2 | Space: positions, lines, offside | Model boundary | Low, **resolved** |
| S3 | Sub-second order between events from different sources | Semantics (1.1) | Medium |

### GAP-S1: event-driven clocks

`within` counts wall-clock time. Playing time runs only while the ball is live. **Resolved** as proposed, with `on <clock>` for durations; a clock timer needs a wall-clock competitor (semantics 1.5). The proposal: a `clock` definition, a duration derived from events (`runs on`, `stops on`, `resets on`), usable wherever a calendar is (`within 24s in GameClock`). It is general: an SLA clock that pauses while waiting for the customer is the same construct, so this is not a sports feature.

### GAP-S2: space

Offside and the three-point line are geometry. **Proposal: keep it out.** Positions arrive as facts from an adapter or as a referee's judgement, which is how the games themselves work.

**Resolved** as proposed (model 6.5): positions are observed metrics from a tracking adapter, and the call is evidence recorded by the referee.

### GAP-S3: precise order

A buzzer beater turns on milliseconds between two sources (the shot, the clock). **Proposal:** a declared time precision per event source, and a rule that orders events from a designated authoritative source (the timing system) before ties fall back to recording order.

## Next

1. ~~Decide S1.~~ Done 2026-12-07.
2. ~~Decide S2.~~ Done 2026-12-07. Decide S3.
3. Use `clock` for the SLA that pauses while waiting for the customer in round 1's incident case.
