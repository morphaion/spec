# Sufficiency test, case 6: diagnosis and treatment

Draft, 2026-12-07. GAP-H3 accepted as `differential` (model 4.3, semantics 5.1); GAP-H1 and H2 accepted as values from outside (model 6.5, semantics 2.5); H4 is open.

Clinical work is the model's own loop: an observed problem (symptoms), a hypothesis (diagnosis), an intervention (treatment), and a measured outcome that supports or contradicts the hypothesis. This case tests whether that loop, and the consistency and precedence check accepted from the constitution case (model 6.4), carry over to medicine.

A fictional ward. Every clinical rule and number is illustrative and simplified; nothing here is medical advice. Software that supports diagnosis or treatment may be regulated as a medical device; that has not been checked and is out of scope.

## Files

| File | Stresses |
|---|---|
| [`clinical.morph`](clinical.morph) | Personal data, late lab results, metrics from devices, guidelines with precedence, drug interactions |
| [`care.morph`](care.morph) | Diagnosis as knowledge, consent, a treatment plan with an outcome, the work-up process, a tumour board, deviations |

## What fitted

| Need | Construct |
|---|---|
| Patient data seen only by the care team | `personal`, `visible to` |
| A lab result that arrives hours after the sample | valid time vs recorded time |
| Heart rate, kidney function from devices and labs | `metric … from port(…)` |
| Diagnosis before it is confirmed | Knowledge as an assumption (model 4.3) |
| Treatment with an intended effect | request with `must`, `expects`, `assumes` |
| Treatment did not work | missed outcome → Issue; assumption contradicted unless a confounder (non-adherence, infection) was recorded |
| Guideline vs safety rule (statin in a pregnant diabetic) | consistency check finds the conflict; `precedence` by rank resolves it; the guideline is *defeated* for that patient |
| Two drugs that must never be combined | `invariant`, rejected at commit even under concurrent prescriptions |
| Dose per kg | linear arithmetic (a constant times a field) |
| No result within six hours → escalate | `first` with a timer |
| Consent and its revocation | events + `derive` |
| Tumour board, AI only advisory | `board` |
| Physician deviates from a guideline | waiver, reported apart |

## Gaps

| # | Gap | Kind | Severity |
|---|---|---|---|
| H1 | Likelihoods on knowledge (pre- and post-test probability) | Model | High, **resolved** |
| H2 | Non-linear clinical formulas (eGFR, body surface area) inside rules | Language | Medium, **resolved** |
| H3 | Differential diagnosis: competing, mutually exclusive assumptions tested together | Model (4.3) | High, **resolved** |
| H4 | The patient as approver of a waiver, with consent as evidence | Pattern (6.3) | Low |

### GAP-H1: likelihoods

Assumption states are discrete on purpose (semantics 5), which keeps every check decidable. Diagnosis reasons with probabilities that tests update. **Options:** keep probabilities outside, as a metric from a decision-support adapter that rules may only compare against a threshold (decidable, cheap); or add a probabilistic layer to Knowledge, explicitly outside the decidable fragment, the way judgement is. The first is enough for this case.

**Resolved** with the first option (model 6.5, semantics 2.5): a probability is a computed metric from a decision-support adapter, recorded with the findings it was computed from. Rules compare it with thresholds, and a derivation may map it to a degree of belief; assumption states and degrees stay discrete and decidable.

### GAP-H2: non-linear formulas

eGFR and body surface area are not linear. Morph keeps arithmetic linear so conditions stay decidable. **Proposal:** a declared *computed metric*: a named, versioned function supplied by an adapter, used in rules as an opaque value. The consistency check then treats it as a free variable, which is sound but may report a conflict that real values never reach.

**Resolved** as proposed (model 6.5, semantics 2.5), with a declared range that bounds the variable. A constant times a metric stays linear, so the chemotherapy dose rule is written directly: `require dose_mg <= 100 * patient.bsa` (`clinical.morph`).

### GAP-H3: differential diagnosis

Today an assumption belongs to one request and is tested by that request's outcomes. A differential is several assumptions that compete: evidence for one is evidence against another, and usually at most one is the cause. **Resolved** as a general construct, with findings that support or rule out, a `CandidateChosen` decision, and an *exhausted* Issue when every candidate is ruled out. The proposal: a `differential` group of assumptions with an `exclusive` flag; a test result recorded against the group moves all members at once. It also serves non-medical root-cause analysis (incident case 4), which suggests a general pattern rather than a medical one.

### GAP-H4: the patient approves

Waivers name a role as approver. A clinical deviation is often the patient's own decision. **Proposal:** let `waivable by` name an actor field (`waivable by patient`) and require a matching consent event as the waiver's evidence.

## Expected output

```
morph check examples/health

✗ conflict   StatinForDiabetics × NoStatinInPregnancy on Patient
             when pregnant and diabetic and age >= 40
             resolved: NoStatinInPregnancy prevails (ClinicalOrder: safety > guideline)
✓ invariant  NoWarfarinWithNsaid
✓ sound      DiagnosticWorkup v1
```

## Next

1. ~~Decide H3.~~ Done 2026-12-07.
2. Decide H1, H2 and H4.
3. Use `differential` for root causes in round 1's incident case.
4. A later round with clinicians, on a real (anonymized) pathway.
