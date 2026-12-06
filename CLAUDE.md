# CLAUDE.md

Guidance for Claude Code and other AI agents working in this repository.

## What this is

Morphaion is a model for describing systems that keep changing (software, business processes, organizations), built so that humans and AI agents can define, change and manage them in one shared model. Tagline: **Form, change, relation, evolution, time.**

> Everything is a typed entity, connected to others, changing over time through events produced by actors.

Status: early design. The model spec is the source of truth; the Go core is a starting point.

## Read first

1. `docs/model.md`: the full specification (primitives, type system, 11 standard concepts, axioms, patterns, Datalog rules, architecture, prior art)
2. `docs/roadmap.md`: open decisions and next steps
3. `agent-workbench/sessions/`: handoff notes from earlier sessions, newest first

## The model in brief

- **3 primitives:** `Entity` (ID + type; attributes are derived from events), `Relation` (typed, directed, created and ended by events), `Event` (the only immutable record: one actor, targets, payload, `ValidAt` + `RecordedAt`, `Causes []ID`, optional `Group`)
- **Meta:** `Type` is an entity whose type is itself. Types are defined and revised through events.
- **11 standard concepts:** Actor, Component, Knowledge, Request, Requirement, Issue (entity types); Event, Relation (primitives); Lifecycle (part of a type); Time (dimension); State (derived: `fold(Events ≤ t)`)
- **One loop:** Issue → Request → Events → State → Requirements evaluated → closed or new Issue → Knowledge updated
- **Architecture:** hexagonal. The core knows only primitives, types and rules; storage, rule engine, verification, discovery and write-back are ports with adapters.

## Rules that must hold in code

These are axioms from `docs/model.md` §5. Don't break them; if a change seems to need it, update the spec first and say so.

- Every event has exactly one actor and both timestamps (`Event.Validate`).
- State changes only through events. Events are never updated or deleted; corrections are new events.
- An event group is appended entirely or not at all.
- State is never stored as truth; it is folded from events (bitemporal: valid time and recorded time).
- Collective decisions are derived from individual vote events plus a consensus requirement; there are no multi-actor events.

## Repository layout

```
README.md          overview
CLAUDE.md          this file
docs/              model.md (spec), roadmap.md
brand/             logo (SVG, PNG 512/1024)
core/              Go module github.com/morphaion/core
agent-workbench/   working area for AI agents (see its README)
```

## Working in core/

- Go 1.22+, standard library only. Keep it dependency-free unless a decision in `docs/roadmap.md` says otherwise.
- Before finishing any change: `cd core && gofmt -l . && go vet ./... && go test ./...`
- New behaviour needs a test. Bitemporal behaviour needs a test that checks both "valid at" and "as of".
- Ports live in `ports.go`; adapters go in their own files or packages, never into the core types.

## Conventions

- Code, docs and commit messages in English.
- Keep `docs/model.md` in sync with the code: if the code changes a concept, axiom or relation type, update the spec in the same change.
- Record decisions in `docs/roadmap.md` (move them from "Open decisions" when settled) or as a Decision note in `agent-workbench/notes/`.
- Do not add a license file; the license is an open decision.

## Agent workbench

Use `agent-workbench/` for anything an agent produces while working that is not product code or spec:

- `plans/`: a plan before a non-trivial change (one file per task)
- `notes/`: findings, research, decision drafts
- `sessions/`: a short handoff note at the end of a working session (what changed, what is next)
- `scratch/`: throwaway files; ignored by git

At the end of a session, write a handoff note in `sessions/` named `YYYY-MM-DD-topic.md`.
