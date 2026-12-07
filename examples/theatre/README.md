# Sufficiency test, case 8: a play

Draft, 2026-12-07. GAP-T2 accepted as beliefs (model 4.3, semantics 5.2); T1 and T3 are open.

A play has two models: the production (a company that stages a show every night) and the story (people, facts and secrets inside it). The production is ordinary work. The story tests what no earlier case did: what different actors *know* and *believe*, what is hidden from whom, and facts revealed long after they happened.

"The Keeper's Ledger" is an invented three-act mystery, written for this test; see the summary at the top of [`play.morph`](play.morph).

## Files

| File | Stresses |
|---|---|
| [`production.morph`](production.morph) | Casting, understudies, tech week, cues triggered by lines, running time on stage, the show night |
| [`play.morph`](play.morph) | Hidden facts, dramatic irony, a flashback, the whodunit as a differential, fair-play rules, beliefs and lies, a play within the play |

## What fitted

| Need | Construct |
|---|---|
| A character vs the performer playing it | `Concept` + a `plays` relation, changed by events |
| Who plays Iris tonight | `schedule`, overrides as events |
| No cast changes in tech week | `calendar` with a freeze, a rule |
| A light cue on a given line | a reaction, with the line as its cause |
| Running time, not counting the interval | `clock` (semantics 1.5) |
| The audience sees what a character does not | `visible to role(Audience)` |
| The killer is revealed in the last scene | `sealed until scene(3, 4)` |
| A flashback | an event recorded late with an earlier valid time (semantics 1.4) |
| Who did it? | an exclusive `differential` with findings and a final choice (semantics 5.1) |
| The playwright's craft rules: the choice comes last, fair play | rules over the differential's findings |

The production fitted with no new construct. The whodunit fitted thanks to the differential accepted the same day: the four candidates, seven findings and the reveal are the same structure as a diagnosis or a root-cause analysis.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| T1 | Nested worlds: a play within the play, with its own facts and time | Model | Medium |
| T2 | Beliefs held by an actor, including false ones and lies | Model (4.3) | High, **resolved** |
| T3 | Two time axes inside a fiction: story time and performance time, per audience | Model (4.9) | Low |

### GAP-T2: beliefs

The most general gap. Visibility answers "who may read this fact"; a belief answers "what does this actor hold true", which can be wrong, unseen or a lie. **Resolved** with beliefs and assertions recorded apart, and *mistaken* and *insincere* derived relative to what the model holds. The proposal: knowledge with a *holder*: an actor, a candidate or statement, a confidence, and the findings it rests on. The model's own Knowledge (rules, decisions, approved facts) is then the organization's belief, and the rest are individual ones. It serves well beyond theatre: negotiations, investigations, and above all AI agents, whose working assumptions should be recorded as theirs and not as the system's.

### GAP-T1: nested worlds

A play within the play is a world whose events are true inside it and only claims outside. **Proposal, tentative:** reuse modules: a module can be marked as a world, its events never change the outer state, and relations from it to the outer world are claims. Simulations, training exercises and what-if branches have the same shape, which links this gap to `morph plan` overlays (roadmap, open decision on storage).

### GAP-T3: story time and performance time

In a story, valid time is story time and recorded time is when the audience learns it. But each performance has its own audience, so "recorded" happens again every night. **Proposal: probably not a gap.** Each performance is a replay of the same story log, and what the audience knows at a moment is the story as known at that scene. Recorded here only to check it in review.

## Next

1. ~~Decide T2.~~ Done 2026-12-07, together with A2.
2. Decide T1 and T3.
