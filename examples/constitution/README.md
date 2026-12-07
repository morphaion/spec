# Sufficiency test, case 5: a constitution

Draft, 2026-12-07. GAP-C1, GAP-C2 and GAP-C3 accepted and written into the model (model 6.4, semantics 2.4, language "Precedence"); GAP-C4 to C6 are open.

Round 1 ([`docs/sufficiency-test.md`](../../docs/sufficiency-test.md)) tested processes that run *under* rules. The ISO 27001 example tested processes *against* an outside standard. A constitution goes one step further: it says how rules themselves are made, checked, overturned and changed, including the rules for changing it. It is a test of the model's own evolution machinery, written as a domain.

Valdoria is a fictional parliamentary republic. No real constitution or law is modelled; all numbers and rules are invented. A real constitution is a later round, done with lawyers.

## Files

| File | Stresses |
|---|---|
| [`constitution.morph`](constitution.morph) | Organs as boards, offices, the hierarchy of norms |
| [`rights.morph`](rights.morph) | Rights that need judgement; a direct and an indirect conflict between statutes |
| [`legislation.morph`](legislation.morph) | A bill as a request whose text is a Morph file; veto and override; `morph plan` on a bill |
| [`judicial-review.morph`](judicial-review.morph) | Petitions, rulings, precedent, annulment ex nunc and ex tunc |
| [`amendments.morph`](amendments.morph) | Qualified majorities, a referendum, a rule that governs its own change, entrenched articles |

Rules of the test are those of round 1: write it as it would really run, and mark what cannot be said as `GAP-Cn` with the syntax one would want.

## Result in one paragraph

The core held again: organs, offices, bills, petitions, rulings and amendments are all entities, relations and events, and no new primitive or concept was needed. What did not fit is the *normative* layer. The model can record that two rules contradict, but cannot detect it in general, say which rule prevails, or express a permission as a norm. And it cannot change a definition retroactively or protect part of one module the way the kernel protects the model. Six gaps were found; two of them (C1 precedence, C2 consistency) are what make the "check laws against each other" use case work at all.

## What fitted

| Need | Construct |
|---|---|
| Parliament, court, quorum, humans only | `board` |
| Bill → committee → vote → veto → override → promulgation | `process … for Bill`, `first`, blocks, `end` |
| Qualified majorities (absolute, 3/5, 2/3), sponsor counts | linear arithmetic and `count` |
| Deadline to promulgate | `within 15d of adopted` |
| Referendum not yet held | requirement status *unknown*, not violated |
| A bill's effect on existing law, before it is adopted | the bill's text is a Morph file, so `morph plan` applies |
| Adoption changes the law | a type-change request approved by a board (axiom 6) |
| A ruling, precedent, and its reasoning | `Decision` with `references` |
| Rights that no machine can decide | reported as judgement with an owner, as in the ISO 27001 example |
| Annulment ex nunc or deferred | lifecycle transition with a valid time |
| The amendment rule applying to itself | versioned policies; each vote is judged by the rules in force when it was cast (model 5.1) |
| Personal data of citizens | `personal` fields |

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| C1 | Precedence between conflicting norms (rank, lex superior, specialis, posterior) | Pattern + language | Blocking, **resolved** |
| C2 | Joint consistency of rules, with the conflicting set as the cause | Semantics + tooling | Blocking, **resolved** |
| C3 | Obligation, prohibition and permission as norms on actions | Model | High |
| C4 | Void acts: recorded, but without legal effect | Model (axiom 8) | High |
| C5 | Retroactive change to a definition (annulment ex tunc, retroactive law) | Model (5.1) | High |
| C6 | Entrenched parts of a module; a new legal order as a module epoch | Model (5.1) | Medium |

### GAP-C1: precedence

`ArchivesAct_s4` and `DataProtectionAct_s9` contradict. The model raises a conflict Issue (model 4.6) and stops there. A legal system never stops there: a higher norm prevails over a lower one, a special one over a general one, a later one over an earlier one, in an order the legal system fixes.

**Proposal.** A `rank` on rules and a `precedence` declaration on a Knowledge type that orders the three principles. Semantically this is defeasible reasoning: a rule is *defeated* when a conflicting rule prevails over it. It fits stratified Datalog with negation (`applies(r) :- in_force(r), not defeated(r)`), so no new primitive is needed, and the conflict Issue still exists, now with a resolution attached. Precedence is a policy, so other domains (company policy over team policy, contract clause over general terms) reuse it.

**Resolved** as proposed: `precedence`, `rank` and `prevails over` (model 6.4). Still undefined in the files: `require judgement by` (a judgement requirement with an owner) and the norm's `in_force` date, which belongs to GAP-C5.

### GAP-C2: consistency of rules

Today `morph check` catches conflicting *definitions* (two parts declaring a field differently). It does not ask whether a set of *rules* can hold at the same time for the same entity. The retention example is unsatisfiable (t ≥ 10 ∧ t ≤ 5); the model already decides such conditions with SMT (model 8), but only one rule at a time, against a state.

**Resolved** (semantics 2.4) with a minimal core instead of any core, and rules outside the checkable fragment listed as not checked. The original proposal: `morph check` also checks, for every pair or group of rules whose scopes overlap (same type, overlapping tags, overlapping validity), that their conditions are jointly satisfiable. An unsatisfiable group raises a conflict Issue whose causes are the rules in the solver's unsat core. The core is a set that suffices, not always the smallest one. `morph plan` runs the same check on the proposed state, so a bill's report shows conflicts it adds or removes. The solver stays an adapter behind the verification port.

### GAP-C3: norms on actions

Axiom 8 knows one kind of permission: who may perform a transition. Law also needs permission as a norm ("foreign nurses may work in public hospitals"), obligation on an actor ("must hold certificate X") and prohibition. The indirect conflict in `rights.morph` is only visible when all three are present: a foreign nurse employed by a public body must hold X, and X can never be issued to them.

**Proposal.** First try it in the standard library: obligation as a requirement on an actor, prohibition as a guard or invariant, permission as a rule that defeats a prohibition (via C1). Add a new construct only if that fails. This is the deontic O / P / F triple; the test is whether it reduces to what exists.

**Resolved**: it reduces, apart from one clause. A norm is a constraint on the state of an entity: its properties, tags and relations, or the events it takes part in. Obligation is a requirement and prohibition a requirement or an invariant, as today. Permission is the only new piece: a `permit` clause, which grants no access (unlike axiom 8) but says the rules must leave room for a state. It is checked like a requirement for consistency, never enforced (model 6.4). Relations of the subject enter the GAP-C2 check as booleans and enumerations, and rules reached through a relation path of fixed length apply to the subject, so the check stays in the decidable fragment (semantics 2.4). The four statutes in `rights.morph` are then a conflict whose minimal core is all four of them, resolved by `LegalOrder` like any other.

### GAP-C4: void acts

A minister signs a decree outside their competence. In law the act happened and is valid until a court declares it void. Axiom 8 rejects it: it is never recorded, so it cannot be challenged, annulled or counted in history.

**Proposal.** Separate *performing* from *having effect*: in domains that need it, an act without permission is recorded, and its legal effect is derived as void, raising an Issue. Rejecting the act stays the default, so axiom 8 does not change for other domains. This mirrors the existing split between detective rules and preventive invariants.

### GAP-C5: retroactive change to a definition

A ruling ex tunc says a norm never held. A retroactive law says a new rule held from a past date. The model judges the past by the definitions in force *as recorded* (5.1), so neither can be said. Events already have two times; definitions have one.

**Proposal.** Give definition versions a valid time as well as a recorded time, so "as known today, this rule was never in force" is a query like any other. Derivations over the affected range are recomputed; acts that lose their ground become `invalidated transition` Issues (model 4.6), which already exist for retroactive corrections to events. Both readings stay available: the past as judged then, and the past as judged now.

### GAP-C6: entrenchment and new legal orders

Articles 1–3 cannot be amended. A constitution that is replaced (a new constitution, a revolution, a secession) is a break in legal continuity, usually with a clause that keeps earlier law in force where it does not contradict the new order.

This is the model's own kernel/policy split (axioms K and P, epochs in 5.1) applied to one module. Model 5.1 already uses the constitution as its analogy for the kernel.

**Proposal.** `entrenched` on rules of a module: no type-change request may touch them. Changing them opens a new *module epoch* with an explicit translation of earlier definitions, checked under the old epoch, recorded as an event. Kernel epochs then become the special case of the `morphaion` module.

## Expected output

What `morph check` should report on these files. The first conflict works today; the second needs C3:

```
morph check examples/constitution

✗ conflict   ArchivesAct_s4 × DataProtectionAct_s9 on PublicBody
             unsat: retention >= 10y and retention <= 5y
             resolved: DataProtectionAct_s9 prevails (LegalOrder: later)
✗ conflict   impossible obligation for Citizen
             where nationality = foreign and works_as(Nurse) and employer is PublicBody
             causes: CivilServiceAct_s2, HealthAct_s7, CertificateAct_s3, HealthAct_s11
             precedence: unresolved (same rank, no specialis order)
? judgement  Article12_Expression, Article15_PrivateLife
             owner: ConstitutionalCourt
✓ sound      Legislation v1, JudicialReview v1, Amending v1
```

## Next

1. ~~Decide C1 and C2.~~ Done 2026-12-07.
2. Decide C3 to C6. C3 decides whether the indirect conflict can be found at all.
3. Write accepted gaps into `docs/model.md`, `docs/semantics.md` and `docs/language.md`, then record them in `docs/roadmap.md`.
4. A later round: a slice of a real constitution, with lawyers.
