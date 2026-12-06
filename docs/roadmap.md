# Roadmap

## Decisions

- **2026-12-06: Own definition language.** Morphaion definitions (types, rules, requirements, processes, boards, change requests) are written in a dedicated declarative language, working name Morph. It compiles to model events through a check, plan and apply flow. Design draft: [`language.md`](language.md).
- **2026-12-07: Nine extensions from the first sufficiency test.** Linear arithmetic and aggregates; erasure of personal data by crypto-shredding (axiom 2 amended); read permissions and sealed events (axiom 8 amended); metric declarations; calendars and schedules; delegation and waiver patterns; outcome templates on request types; branch blocks and `end`. Details: [`sufficiency-test.md`](sufficiency-test.md).

## Open decisions

1. **Component discovery:** declared by hand, extracted from code, or both?
2. **Lifecycle flexibility:** how much of the fixed core can teams customize?
3. **First vertical:** software change, or the bridge between business processes and software?
4. **Storage:** is an event table plus a graph projection on PostgreSQL enough to start?
5. **License:** open-source core (which license?) and a commercial team layer.

## Next steps

1. **Sufficiency test:** model 5 to 10 real, very different processes (software release, order, hiring, budget approval, incident, audit, supplier selection) and record every gap. Round 1 is done: four cases, nine gaps, no new concept needed, all nine resolved ([`sufficiency-test.md`](sufficiency-test.md)). Round 2 uses processes of a real organization.
2. **Competency questions:** list the questions the model must answer, for example:
   - Which open requests are affected if this rule changes?
   - Which components does this request touch, directly and indirectly?
   - Which active requests conflict with each other?
   - Why was this decision made, by whom, and based on what knowledge?
   - What did the system look like on a given date, as known at another date?
3. **Prototype the core in Go:** primitives, type system, state fold, a simple Datalog evaluator, and one MCP adapter.
4. **Writing:** a Medium series, starting with why changing systems need one formal model in the agent era, and the five pillars.
5. **Name checks:** EUIPO, WIPO Global Brand Database (classes 9 and 42), TÜRKPATENT, domains (.com, .io, .ai, .dev), GitHub organization, social handles.
6. **Publishing:** a technical report on Zenodo first; arXiv later, as a research paper with formal definitions and an evaluation (an endorser is needed for first-time submitters).
