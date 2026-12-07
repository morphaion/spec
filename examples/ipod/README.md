# Sufficiency test, case 13: the design history of a product

Draft, 2026-12-07. Status: proposal, not yet reviewed.

Can the model hold the evolution of a real product over two decades: generations, features that come and go, models that merge, a line renamed, a family that branches and ends? The case is the iPod, 2001–2022.

**Sources.** The English Wikipedia articles [iPod](https://en.wikipedia.org/wiki/IPod) and [iPod Classic](https://en.wikipedia.org/wiki/IPod_Classic), read on 2026-12-07. Part of each page was read in full, the rest only as an automated summary; facts from the summary are marked (s) in the file. The model records what changed and when. It claims nothing about why: the reasons are knowledge with no source yet. The product names belong to their owner and are used here only to describe the history.

## Files

| File | Contains |
|---|---|
| [`lineage.morph`](lineage.morph) | The product type and its revisions, the classic line generation by generation, the family of lines, features reused across products, questions the model answers |

## What fitted

| Need | Construct | Example |
|---|---|---|
| A generation | a revision of the type, with a valid time | 1G (2001) to 6G (2007) |
| The input changed four times | a field whose type is revised; existing products keep their value (migration, axiom 6) | scroll wheel → touch wheel → click wheel |
| A separate model folded into the main line | identity merge (axiom 16) | iPod Photo, June 2005 |
| A line renamed | rename, identity kept (axiom 15) | "iPod" → "iPod classic", 2007 |
| One line replaces another | `supersedes` | nano supersedes mini (s) |
| A feature moves between products | the feature as knowledge, `reuses` with valid times | click wheel: mini, then classic 4G |
| The whole family at any date | the bitemporal fold | March 2005 |
| The end of the line | lifecycle to `discontinued` | iPod touch, May 2022 |
| Two sources that disagree | beliefs (semantics 5.2) | the 6G connector: the article's infobox and text read differently, so it is recorded as what the reader believes, not as a fact |

This case used three of the model's evolution axioms (migration, rename, merge) on real history, for the first time outside a made-up example.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| I1 | Shape and appearance (thinner, rounded, tall) | Model boundary | Low |
| P2 | Variants within a generation (sizes, colour vs mono) | Model | High, seen again (processor case) |

**I1** is proposed to stay out, as with geometry in sports and clock cycles in the processor: CAD files and photos come in as evidence through an adapter.

**P2** is the processor case's open gap. A second domain needing it raises its priority.

## Next

1. Decide P2 (variants), now seen twice.
2. Read the rest of both articles in full before any figure here is cited elsewhere.
