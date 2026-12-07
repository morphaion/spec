# Sufficiency test, case 9: a processor design

Draft, 2026-12-07. Status: proposal, not yet reviewed.

A processor is the most technical case so far: budgets of area, power and timing; an instruction set as a specification; heavy verification by tools; a step that can never be undone (tape-out); and bugs found in silicon. Morphaion does not simulate the circuit. It manages the design and its change, and takes evidence from the tools that do simulate it.

"Pebble" is an invented 32-bit in-order core with five pipeline stages, an optional FPU and configurable caches. All figures are illustrative.

## Files

| File | Stresses |
|---|---|
| [`design.morph`](design.morph) | Block tree, area and power roll-up, timing, the ISA as a requirement library, coverage |
| [`flow.morph`](flow.morph) | Change control, tape-out freeze, verification in parallel, tape-out, errata and their causes, variants |

## What fitted

| Need | Construct |
|---|---|
| Blocks and their hierarchy | Components with `part_of` |
| Area and power that add up the tree | recursive `derive` in a lower stratum, then `sum` |
| Area budget that must never be exceeded | `invariant` |
| Timing slack, coverage from tools | `metric … from port(…)` |
| The instruction set | a requirement library with sources, as for ISO 27001 |
| Simulation, formal proof, timing analysis | adapters that record evidence; parallel steps with `satisfies` |
| Coverage holes accepted one by one | `waivable by` |
| Change control with an advisory lint agent | `board` |
| No changes during the tape-out freeze, unless the board approves | `calendar` + rule |
| Tape-out cannot be undone | `irreversible` |
| A change made to win timing, and whether it did | `expects` + `assumes` tested against baseline |
| A bug found in silicon | an observed Issue; its cause a non-exclusive `differential`; its workaround a waiver with an expiry |

The roll-up was the open question going in: an aggregate over a recursive relation. It fits, because the closure is computed in a lower stratum and the sum reads it from above, which stratification allows.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| P1 | Cycle-level behaviour of the circuit | Model boundary | Low, **resolved** |
| P2 | Variants and product lines: features, products, blocks present only in some | Model | High |
| P3 | Requirements that hold for each member of a named set (timing corners) | Language | Medium |

### GAP-P1: the circuit itself

Whether the pipeline forwards correctly is a property over clock cycles. **Proposal: keep it out**, as with geometry in the sports case (GAP-S2): tools prove it and the model records the proof as evidence.

**Resolved** as proposed (model 6.5): a proof from a formal tool is evidence for a requirement.

### GAP-P2: variants

One design, several products that share most blocks but differ in features, budgets and evidence. **Proposal:** declared features and products on a type, `present when` on parts, and every derived value (area, requirement status, evidence) computed per product. It is general: software product lines, configurable machines and insurance products have the same shape.

### GAP-P3: requirements over a named set

Timing must close in every corner. **Proposal:** a named set (`corners PVT { … }`) and `for each <x> in <set>` on a requirement, expanding to one instance per member, each with its own status and evidence. It stays decidable, since the set is finite and declared.

## Next

1. Review; accept, change or reject P2 and P3 (P1 resolved 2026-12-07).
2. P2 is the second strong candidate after T2 (beliefs): both are general, and both showed up in a domain that seemed narrow.
