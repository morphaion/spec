# Examples

Morph examples that test the model against real kinds of work. Most are **sufficiency tests**: a domain written in Morph as it really runs, with every place the model cannot express marked `GAP-n` and recorded in the case's README. None has been run through a parser yet; `core` does not have one.

Status on 2026-12-07: fourteen cases plus the ISO 27001 example, no new primitive or concept needed so far. Gaps found: 43 in total, 15 resolved and written into the model.

## Cases

| # | Example | What it is | What it showed | Gaps |
|---|---|---|---|---|
| 1–4 | [`sufficiency/`](sufficiency/) | Round 1: a software release, hiring, purchase to pay, incident management. Write-up: [`docs/sufficiency-test.md`](../docs/sufficiency-test.md) | The core held; arithmetic, erasure of personal data and read access were missing | 9, all resolved |
| — | [`iso27001/`](iso27001/README.md) | An organization's processes checked against a slice of ISO/IEC 27001, in three layers: standard, interpretation, practice | How a formal comparison reports uncovered, refuted and unevidenced requirements | none recorded |
| 5 | [`constitution/`](constitution/README.md) | A fictional republic: parliament, bills, a constitutional court, amendments and entrenched articles | Rules that contradict each other must be found and ranked; led to consistency checks and precedence | 6, 2 resolved (C1, C2) |
| 6 | [`health/`](health/README.md) | A hospital ward: diagnosis, treatment with a measured outcome, drug interactions, consent | Differential diagnosis as competing assumptions; led to `differential` | 4, 1 resolved (H3) |
| 7 | [`sports/`](sports/README.md) | The rules of football and basketball: cards, fouls, substitutions, VAR, the shot clock | VAR fits as a retroactive correction; clocks that stop on events led to `clock` | 3, 1 resolved (S1) |
| 8 | [`theatre/`](theatre/README.md) | A production and an invented whodunit, "The Keeper's Ledger" | The mystery fits as a differential; what each character believes did not; led to beliefs | 3, 1 resolved (T2) |
| 9 | [`processor/`](processor/README.md) | An invented CPU core, "Pebble": area and power budgets, timing, the ISA, tape-out, errata | Budgets that add up a block tree fit; product variants do not | 3, open |
| 10 | [`whitepaper/`](whitepaper/README.md) | The Morphaion white paper itself: its claims, the cases as evidence, the technical review | The model found a real drift between the paper and the spec; arguments and the link from text to meaning are missing | 3, 1 resolved (A2) |
| 11 | [`chemistry/`](chemistry/README.md) | A chain reaction with twelve molecules (6 H₂, 6 Cl₂): reactions, conservation of atoms, the chain traced through causes | The deterministic side fits, because a reaction network is a Petri net; cycles that end and questions about every possible run do not | 4, open |
| 12 | [`shortest-path/`](shortest-path/README.md) | An algorithm: shortest routes in a road network that changes through events | Distances, next hops and rules over them fit; the natural recursive definition through `min` does not | 1, open |
| 13 | [`ipod/`](ipod/README.md) | The iPod's design history, 2001–2022, from Wikipedia: generations, input mechanisms, merges, a rename, the family of lines | Real history replays like migrations to one end state (migration, merge); shape stays out; variants are missing again | 2 new (I1, I2) + P2 again, open |
| 14 | [`chess/`](chess/README.md) | The rules of chess: moves, legality, castling, en passant, promotion, endings, clocks | The position as a fold over moves and legality as invariants fit well; "no legal move exists" (checkmate) does not | 5, open |

## Gaps that recur

Some gaps appeared in more than one domain. These are the strongest candidates for the model:

| Gap | Seen in |
|---|---|
| Beliefs held by an actor, as distinct from facts and claims (resolved as beliefs) | theatre (T2), white paper (A2), agents' working assumptions |
| Competing explanations (resolved as `differential`) | health (H3), incident root causes (case 4), theatre, processor errata |
| Time that runs only while something is going on (resolved as `clock`) | sports (S1), SLAs that pause while waiting for the customer (case 4) |
| Keeping something out of the model and taking it as evidence from a tool | sports geometry (S2), processor cycles (P1), chemical kinetics (K3), product shape (I1), chess ratings (CH4) |
| Questions about events that could come next, not only recorded ones | chemistry (K4), chess (CH1) |
| Clock clauses with conditions and adjustments | chess (CH3), football added time |
| Derived values called like functions (`derive` is a relation) | sports, chemistry, processor, shortest path, chess (CH5) |
| Variants within one design | processor (P2), iPod (P2 again) |

## Writing a new case

1. Make a folder with one or more `.morph` files and a `README.md`.
2. In the README: what the case stresses, a "What fitted" table, a "Gaps" table (`# | Gap | Kind | Severity`), one section per gap with a proposal, and next steps.
3. Use invented or simplified domains unless the case is done with the people who run the real one; say so at the top.
4. When a gap is accepted, write it into `docs/` and mark it **resolved** in the case's table.
