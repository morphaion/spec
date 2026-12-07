---
name: spec-consistency
description: Check that the Morphaion spec documents agree with each other (model.md, whitepaper.md, language.md, grammar.ebnf, roadmap.md) and with ../core. Use before a commit that touches docs/, before tagging a release, or when asked whether the spec is consistent.
context: fork
agent: Explore
model: sonnet
effort: low
---

# Spec consistency check

Read-only. Report what disagrees; do not fix anything unless asked.

## Checks

First run `python3 -I scripts/check-consistency.py`. It decides what a machine can: the axiom lists of `model.md` §5 and Appendix A, every stated count, the reserved words of grammar B.6 and `language.md`, and relative links. Report its output; do not repeat those checks by hand. The checks below are the ones that need reading.


1. **Concepts.** Every primitive and standard concept in `docs/model.md` (§3, §4) appears in `docs/whitepaper.md` with the same name and meaning. Counts stated in prose (for example "11 standard concepts", "13 axioms") match the actual lists in both documents and in `CLAUDE.md`.
2. **Axioms.** `docs/model.md` §5 and the white paper's Appendix A list the same axioms, in the same order, with the same meaning.
3. **Language.** Every production in `docs/grammar.ebnf` that `docs/language.md` describes is spelled the same way, and every keyword in `language.md` exists in the grammar. Note reserved words separately.
4. **Roadmap.** Nothing listed under "Open decisions" in `docs/roadmap.md` is already treated as decided in `model.md` or `whitepaper.md`, and vice versa.
5. **Links.** Relative links and section references (`§n`) in `docs/` point at files and sections that exist.
6. **Core.** If `../core` exists: the names in `../core/model` (types, lifecycles, relation types) match `model.md`; the keywords the parser in `../core/morph` accepts match `grammar.ebnf`. If `../core` is missing, say that this check was skipped.

## Report

One section per check. Each finding: both locations (`file:line`), what each says, and which one is the source of truth (`model.md` for the model, `grammar.ebnf` for syntax). End with a one-line verdict: consistent, or the number of findings.
