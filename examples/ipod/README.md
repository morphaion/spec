# Sufficiency test, case 13: the design history of a product

Draft, 2026-12-07. Status: proposal, not yet reviewed.

Can the model hold the evolution of a real product over two decades: generations, features that come and go, models that merge, a line renamed, a family that branches and ends? The case is the iPod, 2001–2022.

**Sources.** The English Wikipedia articles [iPod](https://en.wikipedia.org/wiki/IPod) and [iPod Classic](https://en.wikipedia.org/wiki/IPod_Classic), read on 2026-12-07. Part of each page was read in full, the rest only as an automated summary; facts from the summary are marked (s) in the file. The model records what changed and when. It claims nothing about why: the reasons are knowledge with no source yet. The product names belong to their owner and are used here only to describe the history.

## Files

| File | Contains |
|---|---|
| [`lineage.morph`](lineage.morph) | What does not change: the product and line types, relations, events, the questions the model answers, and the gaps |
| [`changes/`](changes/) | The history as 13 successive change requests, one file per step, named by valid time. Each file holds the request the design team would have written (goal, `must`, `expects`, `assumes`, owner) and the definitions it revises |
| [`changes/replay.sh`](changes/replay.sh) | The commands that record the history in order: `morph plan` and `morph apply` for each change, and one `morph record` per fact (an announcement, a merge, a `reuses` relation, a discontinuation), then `morph render --at 2005-03` |
| [`changes/final.morph`](changes/final.morph) | The model after all 13 steps, folded in order: what `morph render` should show at the end of `replay.sh` |

**Read it as if the design organisation had kept this model from 2001 on.** The dates and design facts come from the sources. The goals, requests, roles, assumptions, requirements and thresholds are invented to show what the model would hold; they claim nothing about Apple's real reasons, people or process.

Read `changes/` in order, or `replay.sh` from top to bottom. A later file redefines what an earlier one declared, so the files are applied one after another, never loaded together. Examples: `Input` gains a value in changes 2, 4, 11 and 12; `IPod` gets its second revision in change 10 (`plays_video`, with `migrate from v1`); change 11 adds `touchscreen`; the 2007 rename to "iPod classic" is of a product line, so it is a recorded fact (`LineRenamed`), not a change of the type.

## The history over time

The source of the history is [`changes/`](changes/). The same history is shown here three ways: the lines on one time axis, what changed on the classic line from one generation to the next, and the events the model records. Dates are the month of announcement; (s) marks facts read only from a summary.

### The family of lines

```mermaid
gantt
    title iPod lines, 2001-2022
    dateFormat YYYY-MM
    axisFormat %Y
    section Classic
    1G scroll wheel        :c1, 2001-10, 2002-07
    2G touch wheel         :c2, 2002-07, 2003-04
    3G dock connector      :c3, 2003-04, 2004-07
    4G click wheel         :c4, 2004-07, 2005-10
    5G video               :c5, 2005-10, 2007-09
    6G "iPod classic"      :c6, 2007-09, 2014-09
    section Photo
    iPod Photo, merged into classic :p1, 2004-10, 2005-06
    section mini
    mini (s), superseded by nano :m1, 2004-02, 2005-09
    section shuffle
    shuffle (s)            :s1, 2005-01, 2017-07
    section nano
    nano (s)               :n1, 2005-09, 2017-07
    section touch
    touch                  :t1, 2007-09, 2022-05
```

### What changed on the classic line

Each row is one revision of the type `IPod`. Bold marks the field that changed in that revision.

| Valid from | Generation | input | screen | storage (GB) | port | plays_video | Model event |
|---|---|---|---|---|---|---|---|
| 2001-10 | 1G | scroll_wheel | mono | 5 | firewire | no | `TypeDefined` |
| 2002-07 | 2G | **touch_wheel** | mono | **10, 20** | firewire | no | `TypeRevised` |
| 2003-04 | 3G | touch_wheel, buttons in a row | mono | **10–40** | **dock_30pin** | no | `TypeRevised` |
| 2004-07 | 4G | **click_wheel** (from the mini) | mono | **20, 40** | dock_30pin | no | `TypeRevised`, `reuses` click wheel |
| 2005-06 | 4G + Photo | click_wheel | **color** | 40, 60 | dock_30pin | no | `IdentitiesMerged` |
| 2005-10 | 5G | smaller click_wheel | color | **30, 60** | dock_30pin | **yes** | `TypeRevised` |
| 2007-09 | 6G | click_wheel | color | — | see beliefs | yes | `LineRenamed` (aluminium front) |
| 2014-09 | — | | | | | | `Transitioned` → discontinued |

Each revision migrates: a product sold as a 2G keeps `touch_wheel` after the type gains `click_wheel` (axiom 6). The fold at any date gives the row valid on that date.

### The events, in order

| Valid time | Event | Target | Payload |
|---|---|---|---|
| 2001-10 | `TypeDefined` | IPod v1 | the fields above |
| 2001-10 | `Transitioned` | classic | announced → on_sale |
| 2002-07 | `TypeRevised` | IPod v2 | input: + touch_wheel |
| 2003-04 | `TypeRevised` | IPod v3 | port: + dock_30pin |
| 2004-02 | `ProductAnnounced` (s) | mini | input = click_wheel; `reuses` click wheel from 2004-02 |
| 2004-07 | `TypeRevised` | IPod v4 | input: + click_wheel; `reuses` click wheel from 2004-07 |
| 2004-10 | `ProductAnnounced` | iPod Photo | screen = color |
| 2005-01 | `ProductAnnounced` (s) | shuffle | screen = screenless |
| 2005-06 | `IdentitiesMerged` | into classic, from iPod Photo | before: two histories; after: one |
| 2005-09 | `ProductAnnounced` (s), `supersedes` | nano supersedes mini | |
| 2005-10 | `TypeRevised` | IPod v5 | plays_video: true |
| 2007-09 | `LineRenamed` | classic | "iPod" → "iPod classic" |
| 2007-09 | `ProductAnnounced` | touch | input = touchscreen |
| 2007-09 | `BeliefStated` | the 6G connector | sources disagree, see "What fitted" |
| 2009-03 | `TypeRevised` (s) | shuffle 3G | input = cable_remote |
| 2014-09 | `Transitioned` | classic | → discontinued |
| 2017-07 | `Transitioned` | nano, shuffle | → discontinued |
| 2022-05 | `Transitioned` | touch | → discontinued; no iPod line is on sale |

### The end state

Replaying `lineage.morph` and changes 01–13 in order, like database migrations, gives one model: [`changes/final.morph`](changes/final.morph), 33 definitions (15 requests). `IPod` is at revision 2 (`plays_video` added in change 10). `Input` has five values, `Screen` three and `Port` two, and every reference resolves. Folding the facts in `replay.sh` gives:

| Line | Name at the end | Last product | State |
|---|---|---|---|
| classic | iPod classic | 6G: click wheel, colour, dock connector, plays video; the Photo merged in (2005-06) | discontinued 2014-09 |
| mini | iPod mini | 1G: click wheel; superseded by the nano | discontinued 2005-09 (s) |
| shuffle | iPod shuffle | 3G: no screen, cable remote | discontinued 2017-07 |
| nano | iPod nano | click wheel, colour | discontinued 2017-07 |
| touch | iPod touch | touchscreen | discontinued 2022-05 |

Relations at the end: mini and classic `reuses` the click wheel; nano `supersedes` mini.

The first fold found four errors, now fixed: the type, not the line, was renamed in 2007, which made the touch and the nano "classic" too; the mini stayed on sale after the nano superseded it; the 5G kept the 4G's mono screen; and `ProductAnnounced` declared none of the fields the records passed. This is the check a parser and `morph plan` would run on every step.

## What fitted

| Need | Construct | Example |
|---|---|---|
| A generation | a revision of the type, with a valid time | 1G (2001) to 6G (2007) |
| The input changed four times | a field whose type is revised; existing products keep their value (migration, axiom 6) | scroll wheel → touch wheel → click wheel |
| A separate model folded into the main line | identity merge (axiom 16) | iPod Photo, June 2005 |
| A line renamed | a `LineRenamed` fact; the line keeps its identity | "iPod" → "iPod classic", 2007 |
| One line replaces another | `supersedes` | nano supersedes mini (s) |
| A feature moves between products | the feature as knowledge, `reuses` with valid times | click wheel: mini, then classic 4G |
| The whole family at any date | the bitemporal fold | March 2005 |
| The end of the line | lifecycle to `discontinued` | iPod touch, May 2022 |
| Two sources that disagree | beliefs (semantics 5.2) | the 6G connector: the article's infobox and text read differently, so it is recorded as what the reader believes, not as a fact |

This case used two of the model's evolution axioms on real history, migration (axiom 6) and identity merge (axiom 16), for the first time outside a made-up example. The rename it first seemed to need turned out to be a fact about a line, not a rename of a definition.

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| I1 | Shape and appearance (thinner, rounded, tall) | Model boundary | Low, **resolved** |
| P2 | Variants within a generation (sizes, colour vs mono) | Model | High, seen again (processor case) |
| I2 | No notation for recorded facts, and no valid time on a definition change: the history is written as a sequence of files and `# event:` comments | Language | Medium |

**I1** stays out, as with geometry in sports and clock cycles in the processor: CAD files and photos come in as evidence through an adapter. **Resolved** as proposed (model 6.5).

**I2**: Morph files describe the definitions as they are now; events are recorded at run time through the actor port. A case that is mostly history needs two things the language lacks: a valid time for a definition change (today a change takes effect when it is applied), and a way to record facts by hand, for examples, tests and imports. `replay.sh` shows both as proposals: `morph apply --valid-from <time>`, and `morph record <Event> field=value … --valid <time>`, checked against the declared event types. It would also give the planned parser tests their input.

**P2** is the processor case's open gap. A second domain needing it raises its priority.

## Next

1. Decide P2 (variants), now seen twice.
2. Decide I2, since the parser needs test input in any case.
3. Fix a spec inconsistency found here: `goal` takes a `Name`, but a goal is a request and a request ID is `ABC-1`, so `goal GOAL-1` does not parse.
4. Read the rest of both articles in full before any figure here is cited elsewhere.
