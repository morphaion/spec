# Roadmap

## Decisions

- **2026-12-06: Own definition language.** Morphaion definitions (types, rules, requirements, processes, boards, change requests) are written in a dedicated declarative language, working name Morph. It compiles to model events through a check, plan and apply flow. Design draft: [`language.md`](language.md).
- **2026-12-07: Nine extensions from the first sufficiency test.** Linear arithmetic and aggregates; erasure of personal data by crypto-shredding (axiom 2 amended); read permissions and sealed events (axiom 8 amended); metric declarations; calendars and schedules; delegation and waiver patterns; outcome templates on request types; branch blocks and `end`. Details: [`sufficiency-test.md`](sufficiency-test.md).
- **2026-12-07: Semantics before features.** Following the first technical review ([`reviews/2026-12-07-technical-review.md`](reviews/2026-12-07-technical-review.md)), the meaning of the existing constructs is fixed before new ones are added: event order and replay, three-valued evaluation, stratified derivations with retraction, invariants checked at commit, process results bound to lifecycles, and modest assumption states for outcomes. Details: [`semantics.md`](semantics.md).
- **2026-12-07: Consistency of rules and precedence.** From the constitution case ([`examples/constitution`](../examples/constitution/README.md)), GAP-C1 and GAP-C2 accepted. `morph check` decides whether the rules on a type can hold together (an ∃∀ problem in linear arithmetic, solved by SMT) and names a minimal core for each conflict. A `precedence` orders rules by rank, specificity and recency, with explicit `prevails over`; the losing rule is *defeated*, a new requirement status reported like a waiver. Unresolved conflicts are Issues; no conflict blocks recording. Details: model 6.4, semantics 2.4, language "Precedence". GAP-C3 to C6 stay open.
- **2026-12-07: Clocks and differentials.** GAP-S1 from the sports case ([`examples/sports`](../examples/sports/README.md)) and GAP-H3 from the health case ([`examples/health`](../examples/health/README.md)) accepted, each as a general construct. A `clock` is time that runs and stops on events, optionally inside a calendar: playing time, shot clocks and SLAs that pause while waiting for the customer (semantics 1.5). A `differential` is a group of competing assumptions on a request, with findings, a choice and mutual rejection when exclusive: differential diagnosis and root-cause analysis (semantics 5.1). GAP-H1, H2, H4, S2 and S3 stay open.
- **2026-12-07: Beliefs.** GAP-T2 from the theatre case ([`examples/theatre`](../examples/theatre/README.md)) and GAP-A2 from the white paper case ([`examples/whitepaper`](../examples/whitepaper/README.md)) accepted together. A belief is knowledge held by one actor, with a degree and grounds, recorded as events and kept apart from what the actor asserts; *mistaken* and *insincere* are derived relative to what the model holds. An agent's working assumptions are its beliefs, and become organization knowledge only through axiom 12 (model 4.3, semantics 5.2).

## Open decisions

1. **Component discovery:** declared by hand, extracted from code, or both?
2. **Lifecycle flexibility:** how much of the fixed core can teams customize?
3. **First vertical:** software change, or the bridge between business processes and software?
4. **Storage:** is an event table plus a graph projection on PostgreSQL enough to start? The data has at least six dimensions: valid time, recorded time, kernel epoch, policy and type version, identity (merges and splits), and hypothetical branches (`morph plan`, what-if). The constitution case ([`examples/constitution`](../examples/constitution/README.md), GAP-C5) adds a seventh: the valid time of definitions themselves. Proposal: keep storage plain and mature, and put the dimensions in the read path, not the database.
   - **One source of truth:** an append-only event log ordered by `(valid, causal rank, recorded, ID)`, each event carrying its epoch.
   - **Dimensions are query coordinates:** state is folded at a point such as `(valid = t1, known at = t2, rules as of = t3, overlay = bill 42)`, and Datalog is evaluated at that point.
   - **Hypotheticals are overlays:** unrecorded events laid over the real log (`L_current ∪ {NewLaw}`), never a copy.
   - **Projections are caches:** the common coordinate ("now, as known today") is materialized; others are folded on demand.
   - **Behind a port:** the fold and Datalog engine in `core` interpret the dimensions, and the store sits behind a port. Candidates considered: XTDB (bitemporal, but tied to the JVM, with no epochs or overlays), Datomic (Datalog and history, but no valid time), TerminusDB and Dolt (branching, but a weak time model). None covers all seven dimensions; all claims about them are unverified and need checking before adoption.
5. **License:** open-source core (which license?) and a commercial team layer.

## Next steps

1. **Sufficiency test:** model 5 to 10 real, very different processes (software release, order, hiring, budget approval, incident, audit, supplier selection) and record every gap. Round 1 is done: four cases, nine gaps, no new concept needed, all nine resolved ([`sufficiency-test.md`](sufficiency-test.md)). Round 2 uses processes of a real organization.
2. **Competency questions:** list the questions the model must answer, for example:
   - Which open requests are affected if this rule changes?
   - Which components does this request touch, directly and indirectly?
   - Which active requests conflict with each other?
   - Why was this decision made, by whom, and based on what knowledge?
   - What did the system look like on a given date, as known at another date?
3. **Prototype the core in Go:** primitives (with the event epoch and the total order of [`semantics.md`](semantics.md)), type system, state fold, a simple stratified Datalog evaluator, and one MCP adapter.
4. **Parser and automatic tests:** a Morph lexer and parser in `core`, run on every example file, so that the grammar is checked by a machine and not only by review.
5. **Sufficiency test, round 2:** the nine scenarios proposed by the technical review (bank transfer, production line, company merger, accounting correction, natural disaster, scientific experiment, auction, subscription, strategic goal), each with competency questions, expected answers and cases that must fail.
6. **Writing:** a Medium series, starting with why changing systems need one formal model in the agent era, and the five pillars.
7. **Name checks:** EUIPO, WIPO Global Brand Database (classes 9 and 42), TÜRKPATENT, domains (.com, .io, .ai, .dev), GitHub organization, social handles.
8. **Publishing:** a technical report on Zenodo first; arXiv later, as a research paper with formal definitions and an evaluation (an endorser is needed for first-time submitters).
