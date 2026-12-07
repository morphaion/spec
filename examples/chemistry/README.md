# Sufficiency test, case 11: a chain reaction

Draft, 2026-12-07. Status: proposal, not yet reviewed.

Can the model describe chemistry? Not the quantum mechanics, and not the rates: the **deterministic side**. Which reactions exist, what they consume and produce, what must always hold, which states can be reached, and, for one recorded run, which event caused which.

The case is the hydrogen–chlorine chain reaction in a closed vessel with twelve molecules (6 H₂, 6 Cl₂), simplified from the textbook mechanism: light splits Cl₂ into two radicals; each radical takes an atom and leaves a new radical (propagation); two radicals meet and the chain ends (termination).

One fact makes this case fit better than expected: a **chemical reaction network is a Petri net**. Species are places, molecules are tokens, reactions are transitions. Morph already maps processes to Petri nets (language 4.3), so the mathematics is the model's own.

## Files

| File | Contains |
|---|---|
| [`reactions.morph`](reactions.morph) | Species, six reactions as data, amounts derived from events, conservation as invariants, the chain as a derivation over causes |

## What fitted

| Need | Construct |
|---|---|
| Molecules and radicals | `Species` components |
| Reactions with coefficients | `Reaction` knowledge with `consumes` and `produces` relations: data, not new syntax |
| How much of each species is present | a linear `derive` over events, never stored |
| No reaction without its reactants | `invariant`: a reaction event that would make an amount negative is rejected at commit |
| Mass is conserved | `invariant` per element; provable once for all runs, as a Petri-net place invariant |
| Light starts the chain | a `Photon` event as the required cause of an initiation |
| Which photon started the chain that made this HCl | events with several causes, and a recursive derivation over them |
| A collision corrected after the fact | a retroactive correction: later reactions that relied on it raise an issue, exactly like VAR in the sports case |
| The state after the 17th reaction | the fold over ordered events |

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| K1 | Cycles of reactions that end because something runs out | Semantics (6) | High |
| K2 | Counts of identical things vs individual identities | Model | Medium |
| K3 | Rates, probabilities and kinetics | Model boundary | Low, **resolved** |
| K4 | Questions about every possible run (reachability), not one recorded run | Semantics + tooling | High |

### GAP-K1: cycles that end

Semantics 6 forbids cycles in the reaction graph, so that no endless chain runs. The propagation pair R2 → R3 → R2 is a cycle, and chemistry needs it. It ends because each turn consumes a reactant that is finite. **Proposal:** allow a cycle when `morph check` finds a *ranking function*: a linear combination of amounts that every reaction on the cycle strictly decreases and that cannot go below zero (here, amount(H₂) + amount(Cl₂)). Finding one is a linear program, so the check stays decidable. The same rule would allow other bounded loops: retries that consume a budget, escalations that use up levels.

### GAP-K2: counts and identities

Twelve molecules can be twelve entities. A mole cannot. The case uses counts per species, which loses "this particular H atom went here". **Proposal:** both views, chosen per type: *individual* (entities with identity, as today) or *population* (an amount per kind, changed by events), with a rule that population types carry no identity-level questions. Stock in a warehouse and seats in a cinema have the same shape.

### GAP-K3: kinetics

Rates multiply concentrations (k·[H₂]·[Cl·]), which is not linear and not deterministic at the molecular scale. **Proposal: keep it out**, like geometry in sports and clock cycles in the processor: a simulator adapter decides which collision happens next and records it as an event, and the model checks what it records.

**Resolved** as proposed (model 6.5): the simulator is an actor that records events, and a rate, where a rule needs one, is a computed metric.

### GAP-K4: reachability

For a recorded run every question has an exact answer. For *all* runs (can a radical be left over? which final states exist? what is the longest chain?) the model needs reachability over a general Petri net. `morph check` proves soundness for workflow nets only. **Proposal:** reachability queries for nets whose state space is bounded, which conservation invariants prove (here: at most 12 H and 12 Cl atoms, so finitely many states). With twelve molecules the space is small enough to enumerate; in general it needs a model checker behind the verification port. Reachability for unbounded nets is decidable but far too expensive, so it stays out.

## Next

1. Review K1 to K4. K1 and K4 together give the model bounded loops and "what can happen", not only "what happened".
2. Count the reachable states for twelve molecules once a prototype exists, as a first measured result.
