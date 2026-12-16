# Step 4 Owner Confirmation Record

## Plain-English Overview

A formal proof proves that code matches its specification, not that the specification matches what the human owner wanted. This document preserves the verbatim `2026-12-08` human confirmations given by `@rbeauchamp` for the `HardToVarySpecification` contract (`v0.1.0`) and documents the `2026-12-12` retirement of the in-Lean `OwnersLog*.lean` string logs into Git history under `lean-intent` `v0.7.0` opt-in confirmation mode—eliminating the synthetic owner-attribution failure seen in `#26` while keeping every formal specification-adequacy, blind-comparison, refinement, and compiled-execution proof intact.

## 1. Original Owner Authority & Verbatim Provenance (`2026-12-08`, `v0.1.0`)

- **Owner:** `@rbeauchamp` (direct owner authority; zero delegation used)
- **Date:** `2026-12-08`
- **Recorded Decisions (preserved verbatim from initial `v0.1.0` confirmation):**
  1. **Core Contract Restatement (09:12 PST):** *"Yes — that contract matches what I want hard-to-vary to enforce and leave out."*
  2. **Fork 1 & Mode Terminology (09:18–09:19 PST):** Require `MODE:` explicitly in every YAML header (refuse five-key headers omitting `MODE:`). Unify mode terminology to **Formal Proof** (`FORMAL_PROOF` / `Mode.formalProof` — Verification: *"Did we build it right?"*) vs. **Empirical** (`EMPIRICAL` / `Mode.empirical` — Validation: *"Did we build the right thing / how does reality behave?"*).
  3. **Fork 2 (09:19 PST):** Keep `## Minimality`, `## Local Rigidity`, and `## Novel Reach` optional on `FORMAL_PROOF` `PARTIAL`/`FAILED` reports (focusing on `## Fail-Closed Diagnosis`), while `EMPIRICAL` reports always require `## Code Premise Checks`, `## Minimality`, and `## Novel Reach`.
  4. **Bounded-Iteration Anti-Quitting Amendment (09:35 PST):** Fold mandatory bounded repair (up to 3 rounds) and mechanical anti-quitting directly into `v0.1.0`:
     - Optional YAML header key `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER` (`Header.earlyStop : Option EarlyStopReason`, omitted on normal `VERIFIED` reports -> `none`, invalid tokens refused via `HeaderError.invalidEarlyStop`).
     - Closed section `SectionKind.iterationLog` (`## Iteration Log`), required whenever `repairRoundsUsed > 0 ∨ status ≠ .verified`.
     - Refuse `EARLY_STOP` on `VERIFIED` reports (`ValidationError.earlyStopOnVerified`).
     - Refuse executed non-`VERIFIED` `FORMAL_PROOF` reports with `< 3` repair rounds and no `EARLY_STOP` (`ValidationError.prematureFormalProofExit`).
  5. **CLI Extras (09:37 PST):** Pure-Lean privacy-safe local JSONL history logging + `hard-to-vary stats` (`HardToVary/History.lean`) and starter skeleton generator `hard-to-vary init --mode formal-proof|empirical` in the unverified CLI shell (`HardToVaryCLI`), leaving `HardToVaryCore` and the three proved contract deliverables unchanged in scope.

### Original Counted Direct Owner Answers (`2026-12-08`)

All **9** original confirmations from `2026-12-08` carry direct human owner authority (`@rbeauchamp`, no delegation) and verdict `confirmed`. The 6 entailment answers remain kernel-checked inside `HardToVarySpecification.Deliverables` (`Deliverable.keeps` proofs on `parseHeaderDeliverable` and `validateReportDeliverable`), so no revision may silently drop or weaken any of them without breaking the Lean proof build:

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

## 2. Retirement of In-Lean `OwnersLog` (`lean-intent v0.7.0` Opt-In Mode, `2026-12-12`, `#29`)

On `2026-12-12` (owner-confirmed `#29`), `hard-to-vary` upgraded `specification/` to `rbeauchamp/lean-intent` `v0.7.0` opt-in confirmation mode, retired `specification/HardToVarySpecification/OwnersLog.lean` and `specification/HardToVarySpecification/OwnersLogEntries.lean` (14,319 lines / ~793 KB) into Git history, and removed `Confirmation.Read.check` from `specification/tools/check.lean`:

- **Why `OwnersLog*.lean` was retired (the `#26` synthetic owner-attribution defect):** Under `lean-intent` `v0.5.0`'s mandatory `Confirmation.Read.check`, strictly tightening `Records.lean` and `Explanations.lean` in `#26` (closing malformed/indented/tilde fence, non-canonical `##` heading, and C0/DEL control-character bypasses for `#21`, `#22`, and `#24`) changed `Render.revisionText` and forced regenerating `OwnersLogEntries.lean` under `by rbeauchamp` / `as owner` with a rewritten `2026-12-12` wording—attributing a peer-reviewed tightening as if it were a fresh verbatim owner quote.
- **Honest separation of confirmations and tightenings:** The original `2026-12-08` verbatim confirmations in §1 remain preserved unmodified here and in Git history (and the retired `OwnersLog*.lean` files remain archived in Git history through tag `v0.3.0`, commit `5a71f3341bb9764f40fb5869ed2077027831b596`, with their unmodified `2026-12-08` entries preserved prior to `#26` at `da0ef81`). Subsequent peer-reviewed strictly-tightening hardenings (such as `#26` closing `#21`, `#22`, and `#24`) are recorded honestly as peer-reviewed tightenings in Git history and [CHANGELOG.md](../CHANGELOG.md) while continuing to satisfy all 6 kernel-checked `Deliverable.keeps` proofs—never rewritten as synthetic owner quotes (see [GOVERNANCE.md](../GOVERNANCE.md#honest-attribution)).
- **Fail-closed retirement guard & preserved formal checks:** `specification/tools/check.lean` (`lake exe spec-check`) now rejects any re-introduced `LeanIntent.OwnersLog` declaration fail-closed so an unchecked `OwnersLog` can never exist silently in `HardToVarySpecification`, while keeping 100% of formal `lean-intent` verification surfaces active (`Cone.requireIndependent`, `CodeAudit.requireCodes`, `Implementation.Read.check`, package-scoped `Required.Read.check`, `Execution.Read.checkStrict`, and standard-axiom auditing).
- **Future refinements and contract changes:** Strictly-tightening refinements and routine specification or documentation updates proceed through normal peer review without mandatory confirmation stops, labeled honestly in Git history and pull requests rather than attributed to the human owner. Escalate to human owners (`@rbeauchamp` and `@richardzip`) only when weakening verification, proof, or confirmed contract guarantees, crossing an un-revertible leak or loss boundary, or hitting an unresolved `>= 2`-round peer deadlock per [GOVERNANCE.md](../GOVERNANCE.md#human-owner-escalation-boundaries).

## 3. Verification Basis & Composite-Type Interim Note

- **Independent Blind Second-Model Comparison:** All 6 bidirectional separation theorems are proved in `HardToVarySpecification.Comparison` and registered in `HardToVarySpecification.Required` (zero `.cases` comparisons, zero unproved directions). See [comparison-notes.md](comparison-notes.md).
- **Composite Types & CodeAudit:** Because all three deliverables operate on composite `HardToVary` types (`Header`, `Section`, `Report`, `HeaderError`, `SectionsError`, `ValidationError`) rather than `LeanIntent.Covered` primitives—keeping `lean-intent` strictly outside `HardToVaryCore`—`CodeAudit` discovers `0` primitive `Verdicts`/`WitnessVerdicts` targets and adequacy instead proves explicit degenerate/attack theorems (`*_interim_const_fails`, `*_extraTest_attack_fails`, `*_refuseGood_attack_fails`, per-input `OPair` + table attacks, healthy-owed, both models, and exhaustive `reason_classified`) for every record.
- **Automated Gate (`lake exe spec-check`):** See [specification/README.md](README.md#verification-gate) for the authoritative verification gate and current audited declaration counts.

## 4. Trusted Computing Base Boundary

Human-intent custody rests on Git history, tracking issues, [GOVERNANCE.md](../GOVERNANCE.md), and this document rather than an automated in-Lean `OwnersLog` string check (which could never cryptographically prove that the human owner spoke the logged words). See [SPEC.md §6](../SPEC.md#6-trusted-computing-base-boundaries--harness-support) for the authoritative Trusted Computing Base boundary (proved `HardToVaryCore`, `HardToVarySpecification`, and `HardToVaryCLI` invariants versus assumed boundaries) and [specification/README.md](README.md#verification-gate) for current `lake exe spec-check` audit coverage.
