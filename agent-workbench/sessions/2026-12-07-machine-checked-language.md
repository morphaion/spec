# 2026-12-07: Gaps closed, and the language checked by a machine

Direction from Ismail: work through the open gaps, then build the parser in `core` and let it check the spec. Chat in
Turkish; everything written into the repositories in English. Mentions in examples use @john_doe, @jane_doe and
@richard_roe.

## Done

Model decisions:

- **Norms are constraints on state** (3ca1f10): obligations and prohibitions are rules over the state; `permit` is a
  satisfiability requirement (some state the rules allow must exist), checked for consistency, never enforced. It
  grants no access (axiom 8). Model 6.4.
- **Values from outside** (a325672): observed metrics, computed metrics and evidence. A computed value is recorded with
  its inputs and never recomputed by the model; when its inputs change it is unknown until recomputed. Within its
  declared range a metric is a free variable for the consistency check. Model 6.5, semantics 2.5.

Language and grammar:

- **Package layers, bare kinds, repeated groups, calendar durations** (17276ee): `module … layer n`; `bare` kinds;
  pattern groups with `?`, `*`, `+`; durations are a (months, fixed time) pair with `y` and `mo`, and compound
  durations such as `2h30m` (semantics 1.6).
- **Findings of the kernel parser** (fbcd56c): reserved words used as a value and as slot labels; `kind … : rule`;
  `within <path>`; a field with two types in the theatre example.
- **`exists` is an aggregate; 14 words reserved for future use** (365062a): `package`, `use`, `export`, `public`,
  `private`, `let`, `assert`, `scenario`, `fact`, `implies`, `xor`, `unknown`, `always`, `eventually`. Words that
  packages use as keywords (`if`, `match`, `every`, `after`, …) are not reserved: a package never adds a reserved word.
- **Layer 3 packages as kind declarations** (cd42d31): `morph.process`, `morph.time`, `morph.observe`,
  `morph.inquiry`. All eleven standard packages are now Morph files. `morph.process` names its BPMN counterparts.
  The grammar now states that a pattern keyword may be a reserved word, that a kind-typed slot takes an instance
  written in place, that a block holds instances and never the owner's clauses, and that number slots take a sign.
  `first` holds `wait` and `after` branches, which removed an LL(2) conflict.
- **`DeclName` is a slot category** (0c53fd5).

Core (github.com/morphaion/core): lexer, kernel parser and kind compiler with an LL(2) check. Every `.morph` file
lexes; all eleven packages parse, compile and pass the LL(2) check. See `core/morph/README.md`.

## Open

- Parser milestone 4 (instances and imports), then the run over all examples, which will report what in them does not
  follow the grammar.
- Generate grammar part D from `packages/` (roadmap step 5).
- BPMN constructs not yet in `morph.process`: signal, message, escalation, timer boundary events. They need a model
  decision first (event or port).
- From earlier sessions: package versions and sources (language 10).
