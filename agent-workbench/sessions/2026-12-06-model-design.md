# 2026-12-06: Model design session

First design session, held in a Claude chat (cloud session `session_01Y11vSv6KnqNQzCKq6oNEgb`; its history could not be teleported to the CLI, so this note carries the context).

## Done

- Started from the observation that issue trackers like Jira don't fit agentic development, and turned it into a general model for changing systems.
- Settled the core: 3 primitives (Entity, Relation, Event), the `Type` meta layer, 11 standard concepts, 3 principles, 13 axioms. Written up in `docs/model.md`.
- Checked prior art: REA, DEMO / Enterprise Ontology, TOVE, CMMN, ArchiMate, UFO. Differences recorded in `docs/model.md` §10.
- Mathematical grounding: typed temporal graph, fold over events, Datalog fixed points.
- Positioned as an architectural pattern first (like hexagonal architecture or DDD), product second; hexagonal ports and adapters for the implementation.
- Added consensus: votes are individual events, the rule is a requirement, the decision belongs to a collective actor.
- Name: **Morphaion** (*morphē* + *aiōn*, form through time). Logo designed: five rings morphing from a circle into a hexagon (`brand/`).
- Go core scaffold in `core/` with tests passing.

## Decisions

- Every event has exactly one actor; collective decisions are derived, not multi-actor events.
- `Event.Causes` is a list.
- The 11 concepts are a standard library of types loaded as data, not hard-coded.
- Start as a layer on top of existing tools (Jira, GitHub, SAP as adapters), not a replacement.
- Publish on Medium and GitHub first; Zenodo for a citable report; arXiv only later as a research paper.

## Next

- `git init` and first commit.
- Sufficiency test: model 5–10 real, different processes and record gaps.
- Competency questions (see `docs/roadmap.md`).
- Core: type registry bootstrap (`TypeDefined` events), lifecycle enforcement on `Transitioned`, a simple Datalog evaluator.
- Name checks: trademarks (EUIPO, WIPO, TÜRKPATENT), domains, GitHub org.
