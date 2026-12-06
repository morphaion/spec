# Morphaion

**Form, change, relation, evolution, time.**

> Everything is a typed entity, connected to others, changing over time through events produced by actors.

Morphaion is a model for describing systems that keep changing: software projects, business processes, organizations. People and AI agents work on these systems side by side. Issue trackers like Jira were built to hand tasks from one person to another. Morphaion is built around the system itself, meaning its components, the knowledge behind them and how they change, so agents can work with full context and humans can see why things are the way they are.

> DDD models the domain of a business. Morphaion models how that domain changes over time.

The name comes from Greek: *morphē* (form) + *aiōn* (age, long time). It means form through time.

## Status

Early design. The conceptual model is specified in [`docs/model.md`](docs/model.md). The Go core in [`core/`](core/) is a starting point, not a working system yet.

## The model in one screen

| Layer | Contents |
|---|---|
| **Core (3 primitives)** | `Entity`, `Relation`, `Event` |
| **Meta** | `Type` is an entity whose type is itself. Types are versioned through events. |
| **Standard library (11 concepts)** | Actor, Component, Knowledge, Request, Requirement, Issue, Event, Relation, Lifecycle, Time, State |
| **Patterns** | Approval flow, SLA and escalation, four eyes, periodic work, handover, consensus decision |

### One loop

```
Issue → Request → Actors produce Events → State changes
      → Requirements are evaluated → closed, or a new Issue
      → what was learned is written back to Knowledge
```

### Five pillars

| Pillar | Greek | In the model |
|---|---|---|
| Form | *eidos* | Types, process definitions, lifecycles |
| Change | *metabolē* | Requests, events |
| Relation | *schesis* | Relations, the component graph |
| Evolution | *exelixis* | Type versions, accumulated knowledge |
| Time | *chronos* | Bitemporal time, `State(t)` |

## Architecture

Hexagonal (ports and adapters). The core knows only the primitives, the type system and the rules. Everything else is an adapter:

- **Driving ports:** actors (humans, agents over MCP), discovery (code, BPMN, ArchiMate, ERP), observation (errors, metrics, complaints)
- **Driven ports:** storage (event store, graph store), rule engine (Datalog), write-back (Jira, GitHub, SAP), verification (tests, metrics, human approval)

## Repository layout

```
morphaion/
├── README.md
├── docs/
│   ├── model.md          # Full specification of the model
│   └── roadmap.md        # Open decisions and next steps
├── brand/
│   ├── morphaion-logo.svg
│   ├── morphaion-logo-512.png
│   └── morphaion-logo-1024.png
└── core/                 # Go module: primitives, type system, ports, state fold
```

## Getting started

```bash
cd core
go test ./...
```

## Prior art

Morphaion stands on earlier work, and the model should be read next to it: REA (McCarthy, 1982), DEMO and Enterprise Ontology (Dietz), TOVE (Fox and Grüninger), CMMN, ArchiMate, UFO (Guizzardi), event sourcing and bitemporal databases. See `docs/model.md` for how Morphaion differs.
