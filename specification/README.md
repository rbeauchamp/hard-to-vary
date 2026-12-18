# `HardToVarySpecification` (Isolated `intent-first` Sub-Package)

This directory is a standalone Lake package (`hard_to_vary_specification`) enforcing the **Option A1** package-isolation boundary for `rbeauchamp/hard-to-vary`:

- **Root package (`HardToVaryCore`, `HardToVary`, `HardToVaryCLI`, `hard-to-vary`):** Depends only on Lean `v4.37.1` stdlib (plus `regula` as its lint driver). Zero `lean-intent` dependency weight ships in the library or binary.
- **Specification sub-package (`HardToVarySpecification`, `spec-check`):** Imports `lean-intent` (`v0.9.0`, opt-in confirmation mode), `regula` (`v0.20.1`), and the parent `hard-to-vary` package (`path = ".."`) to state intent records independently of implementations, prove Step 2 adequacy, prove Step 3 bidirectional blind comparisons, prove Step 5 refinement of the real executing functions, and verify compiled IR reachability (`Execution.Read.checkStrict`), while preserving Step 4 human owner confirmations honestly in [confirmation.md](confirmation.md) and Git history (retiring in-Lean `OwnersLog*.lean` per `#29`).

## Verification Gate

From the repository root, build the root library and executable first, then verify the isolated specification package:

```sh
lake build --wfail
env -u REGULA_FULL lake lint
lake build --wfail HardToVaryCLI
lake build --wfail hard-to-vary
(
  cd specification
  lake build --wfail
  env -u REGULA_FULL lake lint
  lake build --wfail spec-check
  lake exe spec-check
)
```

`spec-check` checks all six formal `lean-intent` verification surfaces plus a fail-closed retired-`OwnersLog` guard with zero findings:

1. **Cone independence (`Cone.requireIndependent`):** Excludes all `61` implementation declarations in `HardToVary.{Header,Sections,Validate}` from the definition cone of all `3` specification records.
2. **CodeAudit scan (`CodeAudit.requireCodes`):** Scans `HardToVarySpecification.*` for `Verdicts`/`WitnessVerdicts` targets (`0` targets because the three deliverables use composite `HardToVary` types to keep `lean-intent` out of `HardToVaryCore`, backed by explicit `*_interim_const_fails`, `*_extraTest_attack_fails`, `*_refuseGood_attack_fails`, and per-input `OPair` theorems).
3. **Retired-`OwnersLog` fail-closed guard (`Confirmation.Read.declaredIn`):** Rejects any `LeanIntent.OwnersLog` declaration in built `HardToVarySpecification` modules under `lean-intent` `v0.9.0` opt-in confirmation mode so an unchecked `OwnersLog` can never be silently reintroduced; human confirmations live honestly in [confirmation.md](confirmation.md) and Git history.
4. **Implementation registration (`Implementation.Read.check`):** Confirms all `3` deliverables are implemented (`0` awaiting).
5. **Package-scoped required obligations (`Required.Read.check` with `Required.lakePackageId`):** Audits all `91` required theorems across the `3` deliverables (`O2`, `O2Run`, `O3`, `O4`, `O5`, `not_o5_eq`, bidirectional `BlindComparison.records`, `OPair`, attack theorems, healthy-owed/both-models/reason-classified, owner consequences, and refinement theorems) scoped to `hard_to_vary_specification`, with `0` deferred `O2Run`, `0` `.cases` comparisons, and `0` unproved comparison directions.
6. **Strict execution reachability (`Execution.Read.checkStrict`):** Verifies all `3` proved implementations (`HardToVary.Header.parseHeader`, `HardToVary.Sections.parseSections`, `HardToVary.Validate.validateReport`, marked `@[noinline]`) are reached in compiled IR of the `hard-to-vary` executable.
7. **Axiom audit:** Verifies all `1055` `HardToVarySpecification.*` declarations, all built specification modules, and all `1460` `.defnInfo`/`.thmInfo` declarations across `HardToVary.{History,CLI,Main}` (`cli_decls_checked=1460`) depend solely on `[propext, Classical.choice, Quot.sound]` with zero `sorry`, custom axioms, or `opaque` declarations.

## Deliverables & Refinement Table

| Specification Record | Executing Implementation | Freedom (`O5`) | Refinement Theorem |
|---|---|---|---|
| `HardToVarySpecification.Records.parseHeaderRecord` | `HardToVary.Header.parseHeader` | `ParseHeaderFreedom` (unique `.ok Header`, any grounded `HeaderRefusal` on invalid input) | `HardToVarySpecification.Refinement.parseHeader_refines` |
| `HardToVarySpecification.Records.parseSectionsRecord` | `HardToVary.Sections.parseSections` | `ParseSectionsFreedom` (unique `.ok (List Section)`, any grounded `SectionsRefusal` on invalid input) | `HardToVarySpecification.Refinement.parseSections_refines` |
| `HardToVarySpecification.Records.validateReportRecord` | `HardToVary.Validate.validateReport` | `ValidateReportFreedom` (unique `.ok ()`, any grounded `ValidationRefusal` on invalid input) | `HardToVarySpecification.Refinement.validateReport_refines` |

## Additional Records

- [confirmation.md](confirmation.md): Verbatim owner confirmation record (`2026-12-08`), Fork 1/2 decisions, bounded-iteration anti-quitting amendment, and `2026-12-12` `OwnersLog` retirement record (`#29`).
- [comparison-notes.md](comparison-notes.md): Independent Step 3 blind second-model integration and bidirectional separation theorems.
