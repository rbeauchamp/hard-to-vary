# Step 3 Blind Formalization Comparison Notes

This note records the Step 3 integration of the three independent blind formalizations (`parseHeader`, `parseSections`, `validateReport`) against `HardToVarySpecification.Records`.

## 1. Elaboration Notes for `HardToVarySpecification/BlindSecondModel.lean`

`specification/HardToVarySpecification/BlindSecondModel.lean` imports only `LeanIntent.Record` and `HardToVary.Types` (never `HardToVarySpecification.Records`, `HardToVarySpecification.Healthy`, or `HardToVarySpecification.Adequacy`) and declares `IntentRecord` values only (no `Deliverable` declarations).

No semantic edits were made to any blind definition, predicate, or property body. Only the following mechanical packaging adjustments were applied so the three standalone blind modules elaborate together in one Lean 4.37 `module` file under this repository's build rules:

1. Combined the three blind modules into `HardToVarySpecification.BlindSecondModel` under separate sub-namespaces (`ParseHeaderIntent`, `ParseSectionsIntent`, `ValidateReportIntent`) to prevent helper-name collisions (`trimChars`, `isBlank`, `isWhitespaceChar`) and satisfy `linter.extra.dupNamespace`.
2. Removed standalone file headers/comments so the repository enforces zero Lean comments (`rbeauchamp/lean-no-comments`), and wrapped the file in `public section` (with `@[expose]` on exposed definitions) so `HardToVarySpecification.Comparison` can unfold blind predicates inside Lean 4.37's module system.
3. Added three top-level aliases (`blindParseHeaderRecord`, `blindParseSectionsRecord`, `blindValidateReportRecord`) at the end of `HardToVarySpecification.BlindSecondModel`.
4. Following the owner's 2026-12-08 Step 4 terminology decision renaming `HardToVary.Mode` constructors `deductive -> formalProof` and `hybridPathology -> empirical` (wire tokens `FORMAL_PROOF` / `EMPIRICAL`), updated only the `HardToVary.Mode` constructor references in `BlindSecondModel.lean` so the module continues to elaborate against `HardToVary.Types` with zero semantic changes to any blind predicate or property.
5. Following the owner's 2026-12-08 09:35 PST bounded-iteration amendment extending `HardToVary.Types` with `EarlyStopReason`, `Header.earlyStop : Option EarlyStopReason := none`, `SectionKind.iterationLog`, `HeaderError.invalidEarlyStop`, and `ValidationError.{earlyStopOnVerified, prematureFormalProofExit}`, applied three minimal type-elaboration updates in `BlindSecondModel.lean` (`h.earlyStop = none` in `ParseHeaderIntent.validBaseEntries`, `| .iterationLog => False` in `ValidateReportIntent.requiresSection`, and `| .earlyStopOnVerified | .prematureFormalProofExit => False` in `ValidateReportIntent.errorWitnessesFault`) to preserve the blind model's exact pre-amendment contract and satisfiability with zero semantic edits to any existing blind predicate.

## 2. Step 3 Specification Fixes Settled from Owner Words

Two specification defects surfaced during Step 3 were settled directly by the owner's words, fixed in `HardToVarySpecification.Records` and `HardToVarySpecification.Healthy`, and re-proved across all Step 2 obligations in `HardToVarySpecification.Adequacy`:

- **Fix A (`EMPIRICAL` required sections):** Updated `RequiredSection` (`Records.lean`) and `requiredForHeader` (`Healthy.lean`) so `.codePremiseChecks` is required whenever `h.mode = .empirical`, and `.minimality` and `.novelReach` are required whenever `h.status = .verified ∨ h.mode = .empirical`. Witness theorem: `HardToVarySpecification.Adequacy.validateReport_empirical_partial_requires_sections`.
- **Fix B (Case-insensitive `"none"` tooling check on `STATUS: VERIFIED`):** Added `IsNoneTooling (s : String) : Prop := s.toList.map Char.toLower = ['n', 'o', 'n', 'e']` (`Records.lean`) and `isNoneTooling` (`Healthy.lean`), requiring `¬ IsNoneTooling r.header.tooling` when `r.header.status = .verified` and grounding `ValidationRefusal.verifiedWithNoneTooling` on `IsNoneTooling` while keeping `executed = false → tooling = "none"` canonical lowercase. Witness theorem: `HardToVarySpecification.Adequacy.validateReport_refuses_verified_mixedCase_none`.

## 3. Machine-Checked Bidirectional Comparison (`HardToVarySpecification/Comparison.lean`)

All six comparison directions are proved in `specification/HardToVarySpecification/Comparison.lean` with zero `sorry`, wrapped as `LeanIntent.BlindComparison` values (`parseHeaderBlindComparison`, `parseSectionsBlindComparison`, `validateReportBlindComparison`), and audited via `lake exe spec-check` to depend only on `[propext, Classical.choice, Quot.sound]`. Zero directions remain unproved.

| Deliverable | Direction | Theorem | Witness Subject | Concrete Separating Input |
|---|---|---|---|---|
| `parseHeader` | `mine -> blind` | `parseHeader_separates_blind` | `parseHeaderModel` | `fiveKeyHeaderInput` (5-key YAML header omitting `MODE:`) |
| `parseHeader` | `blind -> mine` | `parseHeader_blind_separates` | `blindParseHeaderModel` | `fiveKeyHeaderInput` (5-key YAML header omitting `MODE:`) |
| `parseSections` | `mine -> blind` | `parseSections_separates_blind` | `parseSectionsModel` | `trailingSpaceCloseFenceInput` (`"```yaml\n``` "`, trailing space on closing fence) |
| `parseSections` | `blind -> mine` | `parseSections_blind_separates` | `blindParseSectionsModel` | `trailingSpaceCloseFenceInput` (`"```yaml\n``` "`, trailing space on closing fence) |
| `validateReport` | `mine -> blind` | `validateReport_separates_blind` | `validateReportModel` | `formalProofPartialNoObligSectionsReport` (`FORMAL_PROOF` `PARTIAL` report without `.minimality`, `.localRigidity`, `.novelReach`) |
| `validateReport` | `blind -> mine` | `validateReport_blind_separates` | `blindValidateReportModel` | `formalProofPartialNoObligSectionsReport` (`FORMAL_PROOF` `PARTIAL` report without `.minimality`, `.localRigidity`, `.novelReach`) |

### Summary of Additional Design-Level Differences Observed

- **`parseHeader`:** The blind record leaves exact `MODE:` string tokens open (quantified), skips blank lines inside the YAML block, and trims horizontal spaces around header lines; `parseHeaderRecord` fixes canonical `FORMAL_PROOF` / `EMPIRICAL` tokens and strict `KEY: value` lines.
- **`parseSections`:** The blind record leaves ATX heading level (`1..6`) and exact heading strings open (quantified via `recognizesHeading`), accepts trailing spaces/tabs on closing triple-backtick fences, and treats 4+-backtick or tilde fences as `.ambiguous`; `parseSectionsRecord` fixes exact column-0 `## <Title>` headings matching the eleven closed `SectionKind` titles (including `## Iteration Log`, failing closed as `.unknownHeading` on 1–3 space indented `## ` headings and 0–3 space indented tab-separated or bare `##` lines), requires column-0 backtick fences closing cleanly with `n >= k` backticks and no trailing characters (latching `FenceState.invalid` / `.unclosedCodeFence` on malformed or 1–3 space indented closing fences, 1–3 space indented opening backtick fences, and 0–3 space indented tilde fences), and excludes C0/DEL control characters from non-whitespace section bodies.
- **`validateReport`:** The blind record requires `.minimality` and `.novelReach` on every report and `.localRigidity` on every `FORMAL_PROOF` report regardless of `STATUS`; post-Fix-A and post-amendment `validateReportRecord` requires `.minimality` and `.novelReach` when `status = .verified ∨ mode = .empirical`, `.localRigidity` when `status = .verified`, `.iterationLog` whenever `repairRoundsUsed > 0 ∨ status ≠ .verified`, and enforces anti-quitting (`earlyStopOnVerified`, `prematureFormalProofExit`).

## 4. Owner Fork Resolutions & Bounded-Iteration Amendment (Confirmed 2026-12-08)

Both Step 4 owner forks and the v0.1.0 bounded-iteration amendment were answered and confirmed by `@rbeauchamp` on 2026-12-08 (recorded in [confirmation.md](confirmation.md) and preserved historically in `HardToVarySpecification.OwnersLog` in Git history prior to `lean-intent` `v0.7.0` opt-in retirement):

1. **Fork 1 (`parseHeaderRecord` — `MODE:` key optionality & mode naming):** Confirmed requiring `MODE:` explicitly in every YAML header (`parseHeader_separates_blind` refuses `fiveKeyHeaderInput`) and renaming modes to `FORMAL_PROOF` / `EMPIRICAL` (`formalProof` / `empirical`).
2. **Fork 2 (`validateReportRecord` — `FORMAL_PROOF` `PARTIAL`/`FAILED` section requirements):** Confirmed keeping `Minimality`, `Local Rigidity`, and `Novel Reach` optional on `FORMAL_PROOF` `PARTIAL`/`FAILED` reports (`validateReport_separates_blind` accepts `formalProofPartialNoObligSectionsReport`, updated to `repairRoundsUsed := 3` with `.iterationLog`), while `EMPIRICAL` reports always require `Code Premise Checks`, `Minimality`, and `Novel Reach`.
3. **Bounded-Iteration Anti-Quitting Amendment (2026-12-08 09:35 PST):** Approved adding optional `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER`, `SectionKind.iterationLog` (`## Iteration Log`, required whenever `repairRoundsUsed > 0 ∨ status ≠ .verified`), `earlyStopOnVerified` (`status = .verified → earlyStop = none`), and `prematureFormalProofExit` (`mode = .formalProof ∧ executed = true ∧ status ≠ .verified → repairRoundsUsed = 3 ∨ earlyStop.isSome`). All Step-2 adequacy obligations, Step-3 bidirectional comparisons, and Step-5 refinement proofs were re-verified end-to-end.
