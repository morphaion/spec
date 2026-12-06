# Agent workbench

The working area for AI agents (Claude Code and others) in this repository. Product code lives in `core/`, the spec in `docs/`. Everything an agent produces along the way goes here, so it stays visible and reviewable without cluttering the project.

| Folder | Holds | In git |
|---|---|---|
| `plans/` | A plan written before a non-trivial change, one file per task | yes |
| `notes/` | Findings, research, decision drafts | yes |
| `sessions/` | Handoff notes at the end of a working session | yes |
| `scratch/` | Throwaway files, experiments, temporary output | no |

## Naming

- Plans and sessions: `YYYY-MM-DD-short-topic.md`
- Notes: `short-topic.md`

## Handoff note template

```markdown
# <date>: <topic>

## Done
- ...

## Decisions
- ...

## Next
- ...
```

When a note becomes a settled decision, move its content into `docs/model.md` or `docs/roadmap.md` and leave a one-line pointer here.
