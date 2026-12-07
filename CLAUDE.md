# CLAUDE.md

@AGENTS.md

## Claude Code

The shared configuration is in `.claude/` and tracked in git. Personal settings go in `.claude/settings.local.json`, which git ignores.

- **After an edit of a source document** (`docs/model.md`, `docs/whitepaper.md`, `docs/grammar.ebnf`, `docs/language.md`) a hook reminds you which documents must change with it in the same change.
- **Agent `spec-reviewer`** reviews the meaning of a change from a fresh context: axioms, one source of truth, unsourced claims, unrecorded decisions, impact on `../core`. Run it before proposing a commit that changes `docs/` or `packages/`; `/morphaion:open-pr` runs it.
- **Skill `/decide <decision>`** records a decision Ismail has made: the dated entry in `docs/roadmap.md`, the open decision it settles, and every document and repository it touches. It never makes a decision.
- **Skill `spec-consistency`** checks that the documents agree with each other and with `../core`. Run it before proposing a commit that touches `docs/`.

## Workflow commands

The plugin `morphaion` from morphaion/agent-tools is enabled in `.claude/settings.json`; install it once per machine with `/plugin install morphaion --marketplace morphaion/agent-tools`. It follows the **Work tracking** rules of `AGENTS.md`:

- `/morphaion:start-issue <n>`: assign, In Progress, branch from an up-to-date `main`, plan for non-trivial work
- `/morphaion:open-pr`: gate and reviewer, commit and push after consent, pull request with `Closes #n`, In Review
- `/morphaion:spec-finding <what>`: a `spec-finding` issue in morphaion/spec, linked to the current work
- `/morphaion:handoff [topic]`: the session note in `agent-workbench/sessions/`
