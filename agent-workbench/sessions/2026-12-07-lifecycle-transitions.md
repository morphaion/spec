# 2026-12-07: Lifecycles list states; transitions form a graph and may take time

## What changed

- `lifecycle a, b, c` lists all states (first = initial). Arrows only appear in `transition`.
  Every state a transition, `else`, `moves` or `end` names must be declared.
- Transition sources: one state, `[a, b]`, `*`, `not a`, `not [a, b]`; one transition per source
  state, never the target itself. Triggers: `on A or B`.
- A completed transition into `s` of `T` is the event `T.s` (named lifecycle: `T.field.s`).
- Durable transitions: `completes on …` or `does` (morph.process), `within` (required), `holds`,
  `else`. Events `T.s.started`, `T.s`, `T.s.aborted`. Subject stays in the source state while in
  flight; one transition in flight per lifecycle; a process `end` aborts it.
- Files: grammar D.1 (+ `Does` in D.8), `packages/morph.lifecycle.morph`, language (layers,
  tour, Types, Events and reactions, new "Transitions that take time", 4.1, names, formal
  semantics, checks), semantics 4 and new 4.1, 6, 7, model 4.8, roadmap decision, all examples
  (converted by script; `Cue` in theatre got a lifecycle).

## Next

- `../core`: `Lifecycle` has `Initial` + `Transitions`; it needs a declared state set, source
  sets, completion events and durable transitions.
- Open: pre-empting a transition in flight (semantics 7).
- Whitepaper (Claude Doc) needs no change: its lifecycle row stays true.
