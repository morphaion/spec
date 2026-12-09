<p align="center">
  <img src="brand/morphaion-logo-512.png" alt="Morphaion logo" width="160">
</p>

# Morphaion specification

**One formal model for systems that keep changing.**

A governance and context layer for people and AI agents.

> Everything is a typed entity, connected to others, changing over time through events produced by actors.

Software, business processes and organizations never stop changing, yet they are described in fragments: code, process diagrams, ERP settings, documents, task trackers. Morphaion brings them into one formal model of what exists, why it exists and how it changes over time. People and AI agents work in the same model: agents get the full context they need, every change is governed by explicit rules and approvals, and the effect of a change can be checked before it is made.

> DDD models the domain of a business. Morphaion models how that domain changes over time.

The name comes from Greek: *morphē* (form) + *aiōn* (age, long time). It means form through time, and the motto follows from it: *form, change, relation, evolution, time.*

This repository holds the conceptual specification and the white paper. The reference implementation will live in [`morphaion/core`](https://github.com/morphaion/core).

## Read

| Document | For | Contents |
|---|---|---|
| [White paper](docs/whitepaper.md) | Everyone, start here | The problem, the model, worked examples, architecture, prior art, formal appendix |
| [Manifesto](docs/manifesto.md) | Everyone | Seven principles for turning ideas into change, for people and AI agents |
| [Model specification](docs/model.md) | Implementers, researchers | Every concept, relation type, axiom, pattern and derivation rule |
| [The Morph language](docs/language.md) | Implementers, modellers | Writing Morphaion definitions as code: syntax, grammar, toolchain |
| [Semantics](docs/semantics.md) | Implementers, researchers | Event order and replay, evaluation, concurrency, process results, outcomes, and which guarantee comes from where |
| [Grammar](docs/grammar.ebnf) | Implementers | The full Morph grammar in W3C EBNF |
| [Sufficiency test](docs/sufficiency-test.md) | Everyone | Four real processes written in Morph, and the nine gaps they exposed |
| [ISO/IEC 27001 example](examples/iso27001/) | Modellers, auditors | Checking processes against a standard and finding the gaps |
| [Roadmap](docs/roadmap.md) | Contributors | Decisions, open questions and next steps |
| [Reviews](docs/reviews/) | Contributors | Outside reviews and how each finding was resolved |

## Status

Version 0.1, a proposal. The model is written down but not yet validated against real processes or implemented. Work on the reference implementation has started in [`morphaion/core`](https://github.com/morphaion/core).

## The model in one screen

| Layer | Contents |
|---|---|
| **Core (3 primitives)** | `Entity`, `Relation`, `Event` |
| **Meta** | `Type` is an entity whose type is itself. Types are versioned through events. |
| **Standard library (11 concepts)** | Actor, Component, Knowledge, Request, Requirement, Issue, Event, Relation, Lifecycle, Time, State |
| **Patterns** | Approval flow, SLA and escalation, four eyes, periodic work, handover, consensus decision |

```mermaid
flowchart LR
    I["Issue"] --> R["Request"] --> E["Events"] --> S["State"] --> C{"Requirements met?"}
    C -- "no: a new issue" --> I
    C -- yes --> D["Request completes"] --> K["Knowledge"]
```

### Five pillars

| Pillar | Greek | In the model |
|---|---|---|
| Form | *eidos* | Types, process definitions, lifecycles |
| Change | *metabolē* | Requests, events |
| Relation | *schesis* | Relations, the component graph |
| Evolution | *exelixis* | Type versions, accumulated knowledge |
| Time | *chronos* | Bitemporal time, `State(t)` |

## Give feedback

The most useful feedback is a counter-example:

- a real process that does not fit the model,
- a question the model should answer but cannot,
- an existing standard that already solves part of the problem better.

Open an issue or start a discussion. Every release of this repository is versioned (`v0.1`, `v0.2`, …) so the white paper can be cited by version.

## Repository layout

```
spec/
├── README.md
├── docs/
│   ├── whitepaper.md     # The white paper
│   ├── model.md          # Full specification of the model
│   ├── language.md       # The Morph definition language (draft)
│   └── roadmap.md        # Open decisions and next steps
├── brand/                # Logo: SVG, PNG 512 and 1024
└── agent-workbench/      # Working area for AI agents (plans, notes, handoffs)
```

## Prior art

Morphaion stands on earlier work, and the model should be read next to it: REA (McCarthy, 1982), DEMO and Enterprise Ontology (Dietz), TOVE (Fox and Grüninger), CMMN, ArchiMate, UFO (Guizzardi), event sourcing and bitemporal databases. See the white paper, section 6, for how Morphaion differs.

## License

Each part is licensed for the way it is meant to be used (details in [`LICENSE`](LICENSE)):

| Part | License |
|---|---|
| The white paper, model, semantics, language description and roadmap (`docs/`) | [CC BY 4.0](LICENSES/CC-BY-4.0.txt) |
| The grammar (`docs/grammar.ebnf`) and the standard packages (`packages/`) | [Apache 2.0](LICENSES/Apache-2.0.txt) |
| The examples (`examples/`) | [CC0 1.0](LICENSES/CC0-1.0.txt) |
| The name and logo (`brand/`) | Not licensed |

The reference implementation, [morphaion/core](https://github.com/morphaion/core), is licensed under Apache 2.0. Outside contributions will need a contributor license agreement; its text is in preparation.
