# Plan: a small Morph kernel, features by import

Status: done (2026-12-07), see the handoff note of the same day.

## Direction (from Ismail)

The language must be able to grow by itself, but at its base it must get simpler. It gains capabilities by importing them.
The base must be very plain; the packages that are needed are added on top of it.

## Problem

The grammar has 21 definition keywords (`type`, `event`, `enum`, `namespace`, `tag`, `rule`, `requirement`, `invariant`,
`precedence`, `exclude`, `metric`, `calendar`, `schedule`, `clock`, `differential`, `process`, `board`, `request`,
`derive`, `relate`, `extend`), plus a dozen flow constructs. Each sufficiency case has added one or two more. The model
already avoids this problem: it keeps a tiny seed and loads the standard concepts and policies as data into the
`morphaion` module (model.md §3 and §5). The language does not do the same. Every feature is hard-wired into the grammar,
so growth means a new grammar version.

## Proposal: the language follows the model

1. **Kernel grammar, as plain as possible.** The kernel keeps only `module`, `import`, `type` (fields), `extend`,
   `event`, `rule` (`when` / `require` / `because`), `derive`, expressions, names, literals with units, and the generic
   block (point 2). Everything else leaves the grammar and becomes a package, including what feels basic today:
   `lifecycle`/`transition`/`guard` (a lifecycle is a field plus reaction rules), `enum`, `relate`,
   origins (`renamed`/`merged`/`split from`), `personal`/`sealed`/`visible to`, and `migrate`.
2. **One generic block form.** Every other construct is written as
   `<kind> <Name> <header>? { <clause>* }`, where `<kind>` is a name that resolves through imports, like any other name.
   `clock PlayTime for Match { … }` is the same syntax as `calendar` or `board`. Nested blocks (`parallel { step … }`)
   use the same form. The parser stays LL(2) and never changes when a feature is added.
3. **A kind is a type.** A kind is defined in Morph as a type whose fields give its clause schema (name, type,
   cardinality, contextual keyword). A block is an instance of that type: an entity created by events, like everything
   else. The language server and `morph check` read the schema from the imported definition. This follows `Type : Type`:
   the language describes its own extensions with its own primitives.
4. **Semantics in two tiers.**
   - *Defined kinds*: meaning given by kernel Morph (rules, derives, transitions) in the library itself. Examples:
     `requirement`, `invariant`, `waiver`, `tag`, `board` (consensus is a rule), `precedence`, `differential`.
   - *Native kinds*: meaning that needs the engine (process execution, clocks, calendars, metrics through ports). The
     library declares the schema in Morph and binds the meaning to an engine capability by name
     (`native morph.process/v1`). `morph check` fails on import when the running engine does not offer it.
5. **Packages.** The current constructs move into imported packages, for example `morph.lifecycle` (lifecycle,
   transition, guard, enum), `morph.evolve` (renamed/merged/split from, migrate, relate), `morph.privacy`
   (personal, sealed, visible to), `morph.rules`
   (requirement, invariant, exclude, precedence, waiver), `morph.time` (calendar, schedule, clock), `morph.process`
   (process and flow), `morph.governance` (board, request, tag, namespace), `morph.observe` (metric),
   `morph.inquiry` (differential, belief). `morph.prelude` re-exports the common ones, so short files do not change.
6. **Growth.** An organization or a community writes its own kinds the same way, in its own modules. A new kind is a
   type change: request, plan, approval, events, a version. No grammar release is needed.

## Limits that stay

- Totality and decidability (design principles 1 and 2): a defined kind may only expand into kernel constructs, which
  are already total. There are no macros over arbitrary syntax and no user-defined functions.
- No localized keywords: a kind's name and its clause words are names, but the standard library stays English.
- Contextual keywords: clause words are keywords only inside their kind's block, as they are today.

## Work

1. `docs/language.md`: new section on the kernel and kinds; rewrite §2 (principles), §5 (grammar outline) and §5.5.
2. `docs/grammar.ebnf`: kernel grammar plus the generic block; move the current per-construct rules into a reference
   schema per standard module (an appendix or `docs/stdlib/*.morph`).
3. `docs/model.md`: one paragraph: language kinds are types in the `morphaion` module tree, loaded like the standard
   concepts.
4. Examples: add `import` lines (or rely on the prelude); no meaning changes.
5. `docs/whitepaper.md` and the Claude Doc: short update in the language part.
6. `docs/roadmap.md`: record the decision.
7. `../core`: nothing yet (no parser exists). The future parser is kernel plus generic block plus schema lookup.

## Decisions (2026-12-07)

- A. Schema blocks. A package adds a construct as a kind (a type) whose fields give its clauses; no macros.
- B. `process` and flow are a package (`morph.process`), a native kind.
- C. Explicit imports. No implicit prelude: a file imports every package it uses.
- D. Layers (Ismail: "a todo list simply, a physical product's lifecycle too; the system brings modules when needed"): layer 0 kernel, 1 basics, 2 organization, 3 operations. Imports stay written in the file, but the toolchain adds them: `morph check` names the package, `morph fmt` writes the import.
