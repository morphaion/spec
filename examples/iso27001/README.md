# Example: checking processes against ISO/IEC 27001

This example compares an organization's processes with a slice of ISO/IEC 27001:2022 and shows the problems that a formal comparison finds. It is an illustration of the design; the toolchain does not exist yet.

The text of the standard is not reproduced. Only clause numbers are referenced, and every description is our own summary.

## Three layers

| File | Layer | Says |
|---|---|---|
| [`standard.morph`](standard.morph) | Standard | What must be true, as abstract requirements with a source |
| [`interpretation.morph`](interpretation.morph) | Interpretation | How this organization reads each requirement: concrete, checkable rules that `satisfies` it, or an `exclude` decision with a reason |
| [`processes.morph`](processes.morph) | Practice | What the organization actually does: types, processes, steps and the evidence they record |

The standard can be shared by many organizations. The interpretation and the practice are each organization's own.

## What the check reports

```
morph check --against standard.morph

✗ refuted     A.5.3   AccessManagement lets the requester approve
                      counterexample: @john_doe requests, @john_doe approves
✗ refuted     A.5.18  YearlyAccessReview is not guaranteed by AccessReview
                      counterexample: system.tier = internal → skip_review
✗ no evidence A.5.24  IncidentHandling.triage satisfies IncidentsAreRecorded
                      but records no event
? judgement   6.1.2   RiskCriteriaApproved needs a human approval
                      owner: role(SecurityOfficer)
✗ uncovered   A.8.13  no rule, step or exclusion refers to it
– excluded    A.7.4   "Fully remote company with no premises of its own"

6 requirements: 2 refuted, 1 without evidence, 1 needs judgement, 1 uncovered, 1 excluded
```

Each finding is one kind of gap:

| Finding | Meaning | How it is found |
|---|---|---|
| Uncovered | No rule, step or exclusion refers to the requirement | Traceability over `satisfies` and `exclude` (Datalog) |
| Refuted | A rule exists, but the process does not guarantee it | Every path of the process net is checked; the tool shows one that breaks the rule |
| No evidence | A step claims to satisfy a rule but records nothing | The step has no `records` event |
| Judgement | The rule depends on a human approval | Reported with its owner and the date of the last approval |
| Excluded | A decision says the requirement does not apply | Shown with its reason; the exclusion is itself knowledge that can be reviewed |
| Proven | Every path of the process guarantees the rule, with evidence | Model checking finds no counterexample |

## Fixing the gaps

- **A.5.3:** add `requires approver != requester` to `approve`, or a guard on `AccessRequest`.
- **A.5.18:** remove the `skip_review` branch, or narrow the rule and record that decision.
- **A.5.24:** add `records TriageRecorded` to `triage`.
- **A.8.13:** write a rule for backups and a process that records backup tests, or exclude it with a reason.

After each fix, `morph check` runs again, and `morph plan` shows the effect before the change is applied.
