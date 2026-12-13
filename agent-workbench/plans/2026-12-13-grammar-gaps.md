# Plan: seven grammar gaps from the example run (spec#19)

Issue: morphaion/spec#19 "Constructs the examples use that the grammar lacks: 7 gaps" (found by core#2, milestone 5).
Branch: `19-grammar-gaps`. Status: decided 2026-12-13 (the recommended options, see roadmap); applied in the working tree, not yet committed. Each gap is either an example fix, or a
language change that needs Ismail's decision and a `/decide` entry in `docs/roadmap.md`.

Rule for each gap: add the construct (grammar or a package kind), or rewrite the example without it. Nothing is
added to the grammar without a decision, because every addition widens the LL(2) surface and the checkable fragment.

## Gaps and options

Recommendation is marked (R). Gaps 4 and 5 share one decision.

### 1. `claim` (whitepaper/paper.morph:37, 43, 46, 49, 52)

The examples use `claim Id "text" { stated_in …, source … }`. No package declares it.

- A. Add a `claim` kind to `morph.vocabulary` (R): a named statement with its sources. It reuses the existing
  `stated_in` and `source` slots, and it is the same shape as the belief record (model 4.3).
- B. Rewrite the whitepaper example as a user type. Keeps the grammar smaller, but the paper's own claims then
  have no standard form.

### 2. `every(…)` (chemistry/reactions:86, whitepaper/review:65)

Aggregates are `sum`, `count`, `min`, `max`, `avg`, `exists` (grammar line 258).

- A. Add `every` to `Aggregate` (R). It is the dual of `exists`, true when every generated element satisfies the
  predicate. It stays in the decidable fragment, since `every P` is `not exists (not P)`. `every` is already a
  contextual word (`every Duration`, grammar line 945), and an aggregate is recognized only with `every (`, so LL(2)
  holds. It must also be added to the aggregate names reserved in grammar line 389-399.
- B. Rewrite as `not exists(… where not …)`. No grammar change, but the examples read worse.

### 3. Units after a number (health/clinical:109 `30 ml_min`, processor/design:62 `0 ps`, processor/flow:78 `20 ps`)

Units are declared only on `metric` (grammar line 967) and money (`10_000 EUR`).

- A. Rewrite: declare the metric with its unit (`metric ClearanceRate … unit ml_min`) and write the value through
  it (R). A bare `30 ml_min` would assert a unit that the consistency check cannot compare with others.
- B. Add a quantity literal `Number Unit`, like money. Gives readable literals, but adds a unit system the model
  does not have (conversion, dimension checks). Not recommended without a model decision.

### 4. `later` (health/care:48 `not later ConsentRevoked(…)`)

`later` has no reference point. Later than what?

- A. Adopt a temporal form with an explicit reference (R, together with 5): `ConsentRevoked(p, purpose) after
  ConsentGiven(p, purpose)`, or the consent's own valid time. Needs a decision on the form.
- B. Rewrite as `not ConsentRevoked(…)` with the current state, if "revoked" is a state of the consent.

### 5. `in last 30s before valid_at` (sports/football:113)

`over last` exists only in aggregates (grammar 259-261). The example needs a window that ends at a reference
time other than now.

- A. One temporal window form for expressions: `… in last D [before E]` (R). Covers 4 and 5 with one rule: a
  duration relative to a named time, defaulting to now. The consistency check must treat the window as outside the
  fragment unless E is a fixed time (semantics 1.6 and 2.4 already list temporal operators as not checked).
- B. Rewrite the football rule with an explicit event pair. Works, but leaves `later` open.

### 6. `attaches` in a step (constitution/legislation:45 `attaches plan(text)`)

`StepClause` (grammar 846-852) has `records QName` for evidence events. `attaches` would attach a value to a step.

- A. Rewrite as `records` on a declared evidence event (R). If `plan(text)` is a document, the example should
  declare it as an event first. Nothing new in the grammar.
- B. Add `attaches` to `StepClause` and `morph.process`. Only if an attachment is a different concept from evidence,
  which the examples do not show.

### 7. `require judgement by Court` (constitution/rights:13, 19)

The model already has qualitative requirements: "Needs judgement", reported with its owner and the date of the last
approval (docs/language.md:1305, 1326). The grammar has no clause for them.

- A. Add `require judgement by <Actor>` to `morph.rules` (R). It matches an existing model concept (language 1305),
  so the grammar catches up with the model. The rule is outside the consistency fragment and is listed as "not
  checked", as the semantics already say (semantics 124).
- B. Rewrite as `permit` or a plain requirement. Loses the owner and the review date, which the model promises.

## Proposed decisions for Ismail

1. Gap 1: A (claim kind in `morph.vocabulary`).
2. Gap 2: A (`every` aggregate).
3. Gap 3: A (declared metric with unit).
4. Gaps 4 and 5: A (one temporal window form, `in last D [before E]`), with `later` replaced by an explicit reference.
5. Gap 6: A (`records` on a declared evidence event).
6. Gap 7: A (`require judgement by <Actor>` in `morph.rules`).

Each adopted option becomes one `/decide` entry in `docs/roadmap.md`, then the grammar (`docs/grammar.ebnf`, part D),
`docs/language.md`, `docs/semantics.md` where the check changes, the package, and the examples. `spec-consistency`
and `spec-reviewer` run before any commit.

## Effect on core

After the decisions and the example edits, core's parser run should show the 10 files that failed on these gaps
parsing, or a new list of findings. core#2 is done when every example parses or its failure is tracked here.
