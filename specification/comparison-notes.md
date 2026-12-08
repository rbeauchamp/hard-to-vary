# Step 3 Blind Formalization Comparison Notes

This note records the Step 3 integration of the three independent blind formalizations (`parseHeader`, `parseSections`, `validateReport`) against `HardToVarySpecification.Records`.

## 1. Elaboration Notes for `HardToVarySpecification/BlindSecondModel.lean`

`specification/HardToVarySpecification/BlindSecondModel.lean` imports only `LeanIntent.Record` and `HardToVary.Types` (never `HardToVarySpecification.Records`, `HardToVarySpecification.Healthy`, or `HardToVarySpecification.Adequacy`) and declares `IntentRecord` values only (no `Deliverable` declarations).

No semantic edits were made to any blind definition, predicate, or property body. Only the following mechanical packaging adjustments were applied so the three standalone blind modules elaborate together in one Lean 4.36 `module` file under this repository's build rules:

1. Combined the three blind modules into `HardToVarySpecification.BlindSecondModel` under separate sub-namespaces (`ParseHeaderIntent`, `ParseSectionsIntent`, `ValidateReportIntent`) to prevent helper-name collisions (`trimChars`, `isBlank`, `isWhitespaceChar`) and satisfy `linter.extra.dupNamespace`.
2. Removed standalone file headers/comments so the repository enforces zero Lean comments (`rbeauchamp/lean-no-comments`), and marked the file `@[expose] public section` (with `@[expose]` on exposed definitions) so `HardToVarySpecification.Comparison` can unfold blind predicates inside Lean 4.36's module system.
3. Added three top-level aliases (`blindParseHeaderRecord`, `blindParseSectionsRecord`, `blindValidateReportRecord`) at the end of `HardToVarySpecification.BlindSecondModel`.

## 2. Step 3 Specification Fixes Settled from Owner Words

Two specification defects surfaced during Step 3 were settled directly by the owner's words, fixed in `HardToVarySpecification.Records` and `HardToVarySpecification.Healthy`, and re-proved across all Step 2 obligations in `HardToVarySpecification.Adequacy`:

- **Fix A (Band-2 `HYBRID_PATHOLOGY` required sections):** Updated `RequiredSection` (`Records.lean`) and `requiredForHeader` (`Healthy.lean`) so `.codePremiseChecks` is required whenever `h.mode = .hybridPathology`, and `.minimality` and `.novelReach` are required whenever `h.status = .verified ∨ h.mode = .hybridPathology`. Witness theorem: `HardToVarySpecification.Adequacy.validateReport_hybrid_partial_requires_band2_sections`.
- **Fix B (Case-insensitive `"none"` tooling check on `STATUS: VERIFIED`):** Added `IsNoneTooling (s : String) : Prop := s.toList.map Char.toLower = ['n', 'o', 'n', 'e']` (`Records.lean`) and `isNoneTooling` (`Healthy.lean`), requiring `¬ IsNoneTooling r.header.tooling` when `r.header.status = .verified` and grounding `ValidationRefusal.verifiedWithNoneTooling` on `IsNoneTooling` while keeping `executed = false → tooling = "none"` canonical lowercase. Witness theorem: `HardToVarySpecification.Adequacy.validateReport_refuses_verified_mixedCase_none`.

## 3. Machine-Checked Bidirectional Comparison (`HardToVarySpecification/Comparison.lean`)

All six comparison directions are proved in `specification/HardToVarySpecification/Comparison.lean` with zero `sorry`, wrapped as `LeanIntent.BlindComparison` values (`parseHeaderBlindComparison`, `parseSectionsBlindComparison`, `validateReportBlindComparison`), and audited via `#print axioms` to depend only on `[propext, Classical.choice, Quot.sound]`. Zero directions remain unproved.

| Deliverable | Direction | Theorem | Witness Subject | Concrete Separating Input |
|---|---|---|---|---|
| `parseHeader` | `mine -> blind` | `parseHeader_separates_blind` | `parseHeaderModel` | `fiveKeyHeaderInput` (5-key YAML header omitting `MODE:`) |
| `parseHeader` | `blind -> mine` | `parseHeader_blind_separates` | `blindParseHeaderModel` | `fiveKeyHeaderInput` (5-key YAML header omitting `MODE:`) |
| `parseSections` | `mine -> blind` | `parseSections_separates_blind` | `parseSectionsModel` | `trailingSpaceCloseFenceInput` (`"```yaml\n``` "`, trailing space on closing fence) |
| `parseSections` | `blind -> mine` | `parseSections_blind_separates` | `blindParseSectionsModel` | `trailingSpaceCloseFenceInput` (`"```yaml\n``` "`, trailing space on closing fence) |
| `validateReport` | `mine -> blind` | `validateReport_separates_blind` | `validateReportModel` | `deductivePartialNoObligSectionsReport` (`DEDUCTIVE` `PARTIAL` report without `.minimality`, `.localRigidity`, `.novelReach`) |
| `validateReport` | `blind -> mine` | `validateReport_blind_separates` | `blindValidateReportModel` | `deductivePartialNoObligSectionsReport` (`DEDUCTIVE` `PARTIAL` report without `.minimality`, `.localRigidity`, `.novelReach`) |

### Summary of Additional Design-Level Differences Observed

- **`parseHeader`:** The blind record leaves exact `MODE:` string tokens open (quantified), skips blank lines inside the YAML block, and trims horizontal spaces around header lines; `parseHeaderRecord` fixes canonical `DEDUCTIVE` / `HYBRID_PATHOLOGY` tokens and strict `KEY: value` lines.
- **`parseSections`:** The blind record leaves ATX heading level (`1..6`) and exact heading strings open (quantified via `recognizesHeading`), accepts trailing spaces/tabs on closing triple-backtick fences, and treats 4+-backtick or tilde fences as `.ambiguous`; `parseSectionsRecord` fixes exact `## <Title>` headings matching the ten closed `SectionKind` titles and requires exact closing backtick fences (`n >= k` with no trailing characters).
- **`validateReport`:** The blind record requires `.minimality` and `.novelReach` on every report and `.localRigidity` on every `DEDUCTIVE` report regardless of `STATUS`; post-Fix-A `validateReportRecord` requires `.minimality` and `.novelReach` when `status = .verified ∨ mode = .hybridPathology`, and `.localRigidity` when `status = .verified`.

## 4. Open Owner Forks for Step 4

Two genuine intent forks remain for owner confirmation in Step 4:

1. **Fork 1 (`parseHeaderRecord` — `MODE:` key optionality):** Keep `MODE:` required in every YAML header (`parseHeader_separates_blind` refuses `fiveKeyHeaderInput`), or make `MODE:` optional with default `DEDUCTIVE` (`parseHeader_blind_separates` accepts `fiveKeyHeaderInput`).
2. **Fork 2 (`validateReportRecord` — `DEDUCTIVE` `PARTIAL`/`FAILED` section requirements):** Keep `Minimality`, `Local Rigidity`, and `Novel Reach` optional on `DEDUCTIVE` `PARTIAL`/`FAILED` reports so fail-closed diagnoses need not fabricate undischarged obligations (`validateReport_separates_blind` accepts `deductivePartialNoObligSectionsReport`), or require those sections on `DEDUCTIVE` `PARTIAL`/`FAILED` reports too (`validateReport_blind_separates` refuses `deductivePartialNoObligSectionsReport`).
