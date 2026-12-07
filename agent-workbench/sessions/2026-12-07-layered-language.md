# 2026-12-07: A layered language

Direction from Ismail: the language must be able to grow by itself, but its base must get very plain; capabilities come by import, in layers on top of the kernel, and the system brings packages when they are needed. A todo list or issue tracker should be simple; the life of a physical product should also fit.

## Done

- `docs/grammar.ebnf` (v0.2): four parts. A, the kernel (module, import, type, extend, event, rule, derive, kind, expressions). B, the lexical grammar (reserved words cut to the kernel's). C, kinds: `kind` declarations with patterns of contextual keywords and typed slots, meaning by `native` or `means`, and what `morph check` proves about a package. D, the standard packages by layer, holding every rule that used to be in the grammar. No rule was dropped: `Scope` and `FieldModifier` were absorbed into `Tagged` and kernel extensions.
- `docs/language.md`: principle 8, new sections 2.1 (layers, a todo list, an issue tracker, a pump) and 2.2 (kinds, an `sla` kind made by an organization), updated grammar outline, reserved words, versions, toolchain, open questions.
- `docs/model.md`: bootstrap paragraph: the language follows the model's tiny seed; a kind adds a way of writing, never a concept.
- `docs/roadmap.md`: decision recorded; new next step: write the standard packages as `kind` declarations and generate grammar part D from them.
- `examples/**/*.morph`: import lines added for the packages each file uses.
- The white paper does not describe the language, so it and the Claude Doc are unchanged.

## Open

- Relation-type declarations (`relate plays: Performer -> Character { … }`) are used in chemistry, ipod and theatre, but no grammar rule has ever covered them. Relation is a model primitive, so the declaration probably belongs in the kernel, next to `type` and `event`; then `morph.vocabulary`'s `relate … to … as …` needs another word or the same kernel form. To decide.
- Package versions and sources (language section 10).
- `core`: no parser yet; the future parser is the kernel plus a pattern matcher for kinds.
