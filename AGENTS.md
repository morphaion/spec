# AGENTS.md

Guidance for AI agents (Claude Code, Codex, Cursor and others) working in this repository. Claude Code reads it through `CLAUDE.md`, which adds what is specific to Claude Code.

## What this is

`morphaion/spec` holds the conceptual specification of Morphaion and its white paper. It contains no product code; the reference implementation is the sibling repository `../core` (github.com/morphaion/core).

Morphaion is a model for systems that keep changing (software, business processes, organizations), built so that humans and AI agents can define, change and manage them in one shared model. Tagline: **Form, change, relation, evolution, time.**

> Everything is a typed entity, connected to others, changing over time through events produced by actors.

Status: version 0.1, a proposal open for feedback.

## Read first

1. `docs/whitepaper.md`: the white paper (problem, model, examples, architecture, prior art, formal appendix)
2. `docs/model.md`: the full specification (every concept, relation type, axiom, pattern, derivation rule)
3. `docs/language.md`: the Morph language for writing definitions as code (draft)
4. `docs/roadmap.md`: decisions, open questions and next steps
5. `agent-workbench/sessions/`: handoff notes from earlier sessions, newest first

## The model in brief

- **3 primitives:** `Entity` (ID + type; attributes are derived from events), `Relation` (typed, directed, created and ended by events), `Event` (the only immutable record: one actor, targets, payload, valid time + recorded time, several causes, optional atomic group)
- **Meta:** `Type` is an entity whose type is itself. Types are defined and revised through events.
- **11 standard concepts:** Actor, Component, Knowledge, Request, Requirement, Issue (entity types); Event, Relation (primitives); Lifecycle (part of a type); Time (dimension); State (derived)
- **One loop:** Issue → Request → Events → State → Requirements evaluated → closed or new Issue → Knowledge updated
- **18 axioms:** `docs/model.md` §5 and the white paper's Appendix A. They are the contract the implementation must honour.

## Editing the documents

- English, plain words, short sentences. Concrete examples over abstract claims.
- One source of truth per fact. The model's definitions live in `docs/model.md`; the white paper explains and motivates them. When a concept, axiom or relation type changes, update both in the same change, then check `../core` for code that depends on it.
- The white paper also exists as an editable Claude Doc (shared for review and comments). `docs/whitepaper.md` is the published version: when the doc changes, regenerate the Markdown from it in the same change; never let them drift silently.
- Diagrams in Markdown are Mermaid, so GitHub renders them.
- Never invent references, figures or claims about prior work. Cite only sources that were actually read; mark anything unverified.
- Before finishing a change, run what CI runs: `python3 -I scripts/check-consistency.py` (axiom lists, stated counts, reserved words, links) and `npx --yes markdownlint-cli2@0.18.1 "**/*.md"` (rules in `.markdownlint-cli2.jsonc`).
- Record decisions in `docs/roadmap.md`: move them out of "Open decisions" when settled.
- Licensing is decided (roadmap, 2026-12-07): text CC BY 4.0, `docs/grammar.ebnf` and `packages/` Apache 2.0, `examples/` CC0, `brand/` not licensed. A new folder needs its place in `LICENSE`. Never change a license without Ismail's decision.

## Releases

Releases are tagged `v0.1`, `v0.2`, … so the white paper can be cited by version (the plan is to connect the repository to Zenodo for a DOI per release). Do not tag or release unless asked.

## Repository layout

```
README.md          overview for visitors
AGENTS.md          this file: guidance for AI agents
CLAUDE.md          imports AGENTS.md, adds Claude Code specifics
.claude/           Claude Code config: hooks, skills
docs/              whitepaper.md, model.md, language.md, roadmap.md
brand/             logo (SVG, PNG 512/1024)
agent-workbench/   working area for AI agents (see its README)
```

## Work tracking

Work is tracked in GitHub Issues and the organization board (<https://github.com/orgs/morphaion/projects/1>; Status: Backlog, To Do, In Progress, In Review, Done, Canceled).

- Every change starts from an issue in this repository. A plan in `agent-workbench/plans/` links its issue, and the issue links the plan.
- Branch `<issue-number>-<short-topic>`; the pull request says `Closes #<n>` and gives the gate results. `main` is protected: changes land only through pull requests, and a maintainer merges.
- Work that is dropped: close the issue as not planned (`gh issue close --reason "not planned"`) with a comment saying why, and set Status to Canceled.
- Work that spans repositories has one issue per repository, linked to each other; the spec issue comes first.

## Agent workbench

Use `agent-workbench/` for anything produced while working that is not part of the published documents:

- `plans/`: a plan before a non-trivial change (one file per task)
- `notes/`: findings, research, decision drafts
- `sessions/`: a short handoff note at the end of a working session (what changed, what is next)
- `scratch/`: throwaway files; ignored by git

At the end of a session, write a handoff note in `sessions/` named `YYYY-MM-DD-topic.md`.
