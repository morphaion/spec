---
name: decide
description: Record a decision Ismail has made about the Morphaion spec - move it out of Open decisions in docs/roadmap.md, write the dated entry with its reason, and carry it into every document and repository it touches.
argument-hint: <the decision, in one sentence>
disable-model-invocation: true
model: inherit
effort: medium
---

# Record a decision: $ARGUMENTS

Decisions are Ismail's. This skill records one that Ismail has stated in this session; it never makes one. If the decision, its scope or its reason is not clear from the conversation, ask before writing anything.

## 1. The roadmap

In `docs/roadmap.md`:

- **Decisions:** add an entry at the end of the list, in the form the others use:
  `- **YYYY-MM-DD: <Title in a few words>.** <What was decided, in plain sentences.> <Why.> <Where it comes from: a gap, a review, a case, with a relative link.>`
  Today's date. When it settles an item of **Open decisions**, say so in the entry ("Settles the open decision on …").
- **Open decisions:** remove the item it settles and renumber the list. An item it settles only in part stays, rewritten to the part that is still open.
- **Next steps:** update an item the decision changes.

## 2. Where it lands

Check each and change what the decision touches, in the same change:

| Place | When |
|---|---|
| `docs/model.md` | a concept, relation type, axiom, pattern or derivation rule changes (the source of truth for the model) |
| `docs/whitepaper.md` | the white paper explains or motivates what changed; Appendix A when an axiom changes |
| the white paper's Claude Doc | whenever `docs/whitepaper.md` changes: the two never drift; say what the doc needs if it cannot be changed from here |
| `docs/language.md`, `docs/grammar.ebnf` | syntax or a construct changes (`grammar.ebnf` is the source of truth for syntax) |
| `packages/`, `examples/` | a standard package or an example no longer says what the decision says |
| `LICENSE` | a license decision, or a new folder |
| `AGENTS.md` | the decision changes how the spec is edited |

Keep one source of truth per fact: the definition goes into `model.md` or `grammar.ebnf`; the other documents explain it and point there.

## 3. Other repositories

If code depends on what changed (`../core/model`, `../core/morph`), open an issue in `morphaion/core` (labels `enhancement` and the matching `area:`), link it with this one both ways, and put it on the board with `morphaion-board set <url> "To Do"`.

If a GitHub issue with the label `decision` asked this question, comment with the roadmap entry and close it when the change is merged (`Closes #n` in the pull request).

## 4. Check and report

Run the `spec-consistency` skill over the change, and the `spec-reviewer` agent when `docs/model.md` or the grammar changed. Then report: the roadmap entry as written, the files changed, the issues opened, and anything left for Ismail (for example the Claude Doc). Committing follows `/morphaion:open-pr`.
