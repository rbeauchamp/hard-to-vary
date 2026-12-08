# Step 4 Owner Confirmation Record (`v0.1.0`)

This document records the owner's Step 4 confirmation of the `HardToVarySpecification` intent contract, Fork 1 and Fork 2 decisions, mode-terminology unification, and bounded-iteration anti-quitting amendment prior to Step 5 verification and release.

## 1. Owner Authority & Provenance

- **Owner:** `@rbeauchamp` (direct owner authority; zero delegation used)
- **Date:** `2026-12-08`
- **Recorded Decisions:**
  1. **Core Contract Restatement (09:12 PST):** *"Yes — that contract matches what I want hard-to-vary to enforce and leave out."*
  2. **Fork 1 & Mode Terminology (09:18–09:19 PST):** Require `MODE:` explicitly in every YAML header (refuse five-key headers omitting `MODE:`). Unify mode terminology to **Formal Proof** (`FORMAL_PROOF` / `Mode.formalProof` — Verification: *"Did we build it right?"*) vs. **Empirical** (`EMPIRICAL` / `Mode.empirical` — Validation: *"Did we build the right thing / how does reality behave?"*).
  3. **Fork 2 (09:19 PST):** Keep `## Minimality`, `## Local Rigidity`, and `## Novel Reach` optional on `FORMAL_PROOF` `PARTIAL`/`FAILED` reports (focusing on `## Fail-Closed Diagnosis`), while `EMPIRICAL` reports always require `## Code Premise Checks`, `## Minimality`, and `## Novel Reach`.
  4. **Bounded-Iteration Anti-Quitting Amendment (09:35 PST):** Fold mandatory bounded repair (up to 3 rounds) and mechanical anti-quitting directly into `v0.1.0`:
     - Optional YAML header key `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER` (`Header.earlyStop : Option EarlyStopReason`, omitted on normal `VERIFIED` reports -> `none`, invalid tokens refused via `HeaderError.invalidEarlyStop`).
     - Closed section `SectionKind.iterationLog` (`## Iteration Log`), required whenever `repairRoundsUsed > 0 ∨ status ≠ .verified`.
     - Refuse `EARLY_STOP` on `VERIFIED` reports (`ValidationError.earlyStopOnVerified`).
     - Refuse executed non-`VERIFIED` `FORMAL_PROOF` reports with `< 3` repair rounds and no `EARLY_STOP` (`ValidationError.prematureFormalProofExit`).
  5. **CLI Extras (09:37 PST):** Pure-Lean privacy-safe local JSONL history logging + `hard-to-vary stats` (`HardToVary/History.lean`) and starter skeleton generator `hard-to-vary init --mode formal-proof|empirical` in the unverified CLI shell (`HardToVaryCLI`), leaving `HardToVaryCore` and the three proved contract deliverables unchanged in scope.

## 2. Counted Direct Owner Answers (`HardToVarySpecification.OwnersLog`)

All **9** counted answers in `HardToVarySpecification.OwnersLog.hardToVaryOwnersLog` carry direct owner authority (`rbeauchamp`, no delegation), verdict `confirmed`, and recorded verbatim provenance:

| Deliverable | Answer Kind | Consequence / Target | Authority | Verdict |
|---|---|---|---|---|
| `parseHeaderRecord` | Restatement | Plain restatement of `parseHeaderExplained` | `rbeauchamp` (owner) | `confirmed` |
| `parseHeaderRecord` | Entailment (Fork 1) | `refuses five-key header omitting MODE` | `rbeauchamp` (owner) | `confirmed` |
| `parseHeaderRecord` | Entailment (Amendment) | `refuses invalid EARLY_STOP header value` | `rbeauchamp` (owner) | `confirmed` |
| `parseSectionsRecord` | Restatement | Plain restatement of `parseSectionsExplained` | `rbeauchamp` (owner) | `confirmed` |
| `validateReportRecord` | Restatement | Plain restatement of `validateReportExplained` | `rbeauchamp` (owner) | `confirmed` |
| `validateReportRecord` | Entailment (Fork 2) | `accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach` | `rbeauchamp` (owner) | `confirmed` |
| `validateReportRecord` | Entailment (Amendment) | `refuses EARLY_STOP on VERIFIED report` | `rbeauchamp` (owner) | `confirmed` |
| `validateReportRecord` | Entailment (Amendment) | `refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP` | `rbeauchamp` (owner) | `confirmed` |
| `validateReportRecord` | Entailment (Amendment) | `requires Iteration Log whenever repair rounds > 0 or status != VERIFIED` | `rbeauchamp` (owner) | `confirmed` |

## 3. Verification Basis & Composite-Type Interim Note

- **Independent Blind Second-Model Comparison:** All 6 bidirectional separation theorems are proved in `HardToVarySpecification.Comparison` and registered in `HardToVarySpecification.Required` (zero `.cases` comparisons, zero unproved directions). See [comparison-notes.md](comparison-notes.md).
- **Composite Types & CodeAudit:** Because all three deliverables operate on composite `HardToVary` types (`Header`, `Section`, `Report`, `HeaderError`, `SectionsError`, `ValidationError`) rather than `LeanIntent.Covered` primitives—keeping `lean-intent` strictly outside `HardToVaryCore`—`CodeAudit` discovers `0` primitive `Verdicts`/`WitnessVerdicts` targets and adequacy instead proves explicit degenerate/attack theorems (`*_interim_const_fails`, `*_extraTest_attack_fails`, `*_refuseGood_attack_fails`, per-input `OPair` + table attacks, healthy-owed, both models, and exhaustive `reason_classified`) for every record.
- **Automated Gate (`lake exe spec-check`):**

```text
check ok: records=3 impl_excluded=49 code_audited=0 confirmed_answers=9 implemented=3 required_theorems=91 executed=3 axiom_checked=830
```

## 4. Trusted Computing Base Boundary

- **Proved (`HardToVaryCore` + `HardToVarySpecification`):** `parseHeader`, `parseSections`, and `validateReport` fulfill `parseHeaderRecord`, `parseSectionsRecord`, and `validateReportRecord` respectively; all 3 records are independent of all 49 implementation declarations (`Cone.requireIndependent`); all 3 functions are reached in compiled IR of `hard-to-vary` (`Execution.Read.checkStrict`); and all 830 specification declarations depend only on `[propext, Classical.choice, Quot.sound]`.
- **Proved (`HardToVaryCLI`):** `formalProofTemplate_valid` and `empiricalTemplate_valid` prove both starter skeletons pass `HardToVary.Validate.auditReport`; `parseEntryLine_formatEntryJson`, `parseEntryLine_entryFromOk`, `parseEntryLine_entryFromError`, `parseHistoryContent_formatHistoryLines`, and `summarizeHistory_*` prove pure JSONL history round-trip and summary count-conservation invariants.
- **Assumed / Unproved Boundary (Open Proof Obligations):** Lean `v4.36.0` kernel and runtime, `HardToVary.CLI` / `HardToVary.History` / `HardToVary.Main` filesystem/stdin/stdout/env/clock I/O, CLI argument parsing, JSON/text report and stats rendering, `scripts/hard-to-vary.sh`, and the factual accuracy of external solver/empirical evidence pasted into reports.
