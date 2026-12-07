# Sufficiency test, case 12: shortest paths

Draft, 2026-12-07. Status: proposal, not yet reviewed.

An algorithm rather than a domain: can Morph say what the shortest route between two points is, keep it correct while the network changes, and use it in rules? A small road network of six junctions and seven roads, where roads open, close and change travel time through events.

Morph is declarative, so the case defines *what* a shortest path is. Which algorithm computes it (Dijkstra, Bellman–Ford, an incremental one) is the evaluator's choice and must not change the answer.

## Files

| File | Contains |
|---|---|
| [`routes.morph`](routes.morph) | Junctions and roads, edges derived from open roads, distances by bounded enumeration, the next hop, a requirement that uses distances, and the effect of changes |

The distances quoted in the file (A to F: 6 minutes, 8 with the B–E road closed) were checked with Dijkstra's algorithm outside the model.

## What fitted

| Need | Construct |
|---|---|
| Roads that open, close and change | components with a lifecycle and events |
| Only open roads count | an `edge` derivation over current state |
| No negative travel times | `invariant` |
| Distances | recursion without an aggregate up to a hop bound, then `min` in a higher stratum |
| The next junction on a shortest route, deterministic on ties | a rule in a higher stratum, ties broken by ID |
| "Every junction within 10 minutes of the hospital" | a standing requirement over distances |
| A road closes | distances re-derive with retraction |
| The route the dispatcher saw at 07:55, as known then | the bitemporal fold |
| A closure reported late | retroactive correction; routes given in between raise an issue |
| The effect of building a new road | `morph plan` |

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| G1 | Recursion through `min` and `max` (shortest, cheapest, widest, earliest) | Semantics (2.3) | High |

### GAP-G1: recursion through min

The natural definition, distance(a, b) = min over neighbours m of distance(a, m) + w, makes an aggregate depend on itself, which semantics 2.3 forbids. The workaround enumerates every path up to a hand-written hop bound: correct, but exponential, and the bound is easy to get wrong.

The forbidden definition has one clear meaning. With non-negative weights, `min` only ever lowers a value and every value has a floor, so repeated evaluation reaches a least fixed point: this is Datalog over a lattice (the min-plus semiring), the setting in which Dijkstra and Bellman–Ford are evaluation strategies.

**Proposal.** Allow recursion through `min` (and `max`) when `morph check` can show the recursion is monotone in the aggregate's order: the recursive term only adds non-negative constants or fields declared non-negative (for `min`), and the domain is finite. Otherwise the rule is rejected as today. The same extension gives cheapest supply routes, critical paths in project plans (longest path in an acyclic graph, through `max`), earliest arrival times and widest bandwidth paths.

## Next

1. Review G1. It touches the decidability table (semantics 6), so the guarantee "a unique result, reached in finite time" must be restated for lattice recursion.
2. Check the critical-path case (round 1's release, or the processor case's timing paths) with the same extension.
