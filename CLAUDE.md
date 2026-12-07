# CLAUDE.md

@AGENTS.md

## Claude Code

The shared configuration is in `.claude/` and tracked in git. Personal settings go in `.claude/settings.local.json`, which git ignores.

- **After an edit of a source document** (`docs/model.md`, `docs/whitepaper.md`, `docs/grammar.ebnf`, `docs/language.md`) a hook reminds you which documents must change with it in the same change.
- **Skill `spec-consistency`** checks that the documents agree with each other and with `../core`. Run it before proposing a commit that touches `docs/`.
