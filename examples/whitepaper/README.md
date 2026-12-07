# Sufficiency test, case 10: a research paper

Draft, 2026-12-07. GAP-A2 accepted with GAP-T2 as beliefs (model 4.3, semantics 5.2); A1 and A3 are open.

A paper is more than text: it makes claims, rests them on evidence and on other work, goes through review and revision, and should agree with the thing it describes. This case models the Morphaion white paper itself, version 0.1. The model describes the paper that describes the model.

Every claim, finding and score is taken from [`docs/whitepaper.md`](../../docs/whitepaper.md), the [technical review](../../docs/reviews/2026-12-07-technical-review.md) and the case READMEs; nothing is invented. One threshold (the 10% margin in the agent study) is an illustration and is marked so.

## Files

| File | Stresses |
|---|---|
| [`paper.morph`](paper.morph) | The paper's claims, the sufficiency cases as evidence, the agent study as a planned experiment |
| [`review.morph`](review.morph) | The technical review as findings and revisions, its scores as measurements, the paper's agreement with the model |

## What fitted

| Need | Construct |
|---|---|
| A claim with its source and section | Knowledge with a source |
| Whether a claim holds | assumption states: untested, supported, contradicted, inconclusive |
| Each sufficiency case as an experiment | events with evidence; "no new concept needed" as the measure |
| A planned experiment against a control | request with `expects` and `assumes … tested against control(…)` |
| Review findings and their priority | Issues on the paper |
| A revision that answers a finding | a request that resolves the Issue |
| Review scores before and after | measurement events, one actor each |
| The paper must agree with the model | a standing rule; its violation is an Issue |

## What the model says about its own paper

| Claim | Status | Why |
|---|---|---|
| Three primitives suffice (the central claim) | **Supported** | Nine cases, no new primitive or concept. Not proven: written by the project itself, not parsed, no real organization yet |
| Change and operation are one concept | **Supported** | Every case used requests for both |
| The model can change itself | **Supported** | Policy versions, epochs, renames; the constitution case used them for amendments |
| Agents first-class, output proposed until approved | **Untested** | Stated in axiom 12; no case exercised an agent's proposal being approved or refused |
| Agents do better with the model's context | **Untested** | The agent study of section 7 has not been run |

And one open Issue, found by the model in its own paper: **the white paper does not list the *defeated* status** that model.md gained with C1 and C2. This is the drift noted earlier, now raised by a rule instead of by memory.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| A1 | Argument structure: claims that rest on other claims, with doubt travelling along | Model (4.3) | High |
| A2 | The authors' belief in a claim vs the claim as stated | Model (4.3) | Medium, **resolved** with T2 |
| A3 | Links from claims and definitions to the passages that state them | Model | High |

### GAP-A1: arguments

A claim rests on premises. When a premise is contradicted, every claim resting on it needs review. **Proposal:** a `rests on` relation between pieces of knowledge, and a derived `needs_review` for knowledge, mirroring the one for requirements. Decisions (which rest on assumptions) and diagnoses (which rest on findings) would use it too.

### GAP-A2: belief and claim

Section 7 says the paper "does not yet prove" its model, while the abstract states it plainly. Both are honest: one is the claim, the other the authors' confidence in it. This is GAP-T2 (beliefs) from the theatre case in a second domain. **Resolved** with it: the paper's `Asserted` claim and the author's `BeliefStated` (degree *likely*) are recorded apart.

### GAP-A3: text and meaning

The model can version a section but cannot read it, so "the paper mentions every status" cannot be computed. **Proposal:** a `states` relation from a passage (a Component: a section or paragraph with an ID) to the claim or definition it states, recorded by events. When a definition changes, the passages that state it are flagged. Who records the link, a person or an agent proposing it, is the usual question of axiom 12.

## Next

1. Fix the open Issue: add *defeated* to the white paper (Claude Doc first, then `whitepaper.md`).
2. Review A1 and A3. ~~A2~~ done with T2.
3. Exercise axiom 12 in a case: an agent proposes knowledge, a person approves or refuses it. No case has done so yet, which is why C3 above is untested.
