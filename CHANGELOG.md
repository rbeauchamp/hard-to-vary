# Changelog

All notable changes to `hard-to-vary` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-08

### Added

- **Kernel-Checked Lean 4 Core Library (`HardToVaryCore` / `HardToVary`):**
  - `HardToVary.Types`: closed report grammar (`Status`, `Mode` [`formalProof` / `empirical`], `EarlyStopReason` [`provedImpossible` / `externalBlocker`], `Header`, `SectionKind` including `iterationLog`, `Section`, `Report`, and closed refusal types `HeaderError`, `SectionsError`, `ValidationError`).
  - `HardToVary.Obligations`: abstract explanatory framework (`ExplanatoryFramework`, `Consistent`, `Entails`, `Adequate`, `Minimal`, `LocallyRigid`, `HasNovelReach`, `HardToVaryExplanation`, `CodePremiseCert`, and structural theorems) with zero Mathlib or specification dependencies.
  - `HardToVary.Header`, `HardToVary.Sections`, `HardToVary.Validate`: total fail-closed parser and validator enforcing explicit `MODE: FORMAL_PROOF | EMPIRICAL`, case-insensitive `"none"` tooling rejection on `VERIFIED`, mandatory `EMPIRICAL` sections (`Code Premise Checks`, `Minimality`, `Novel Reach`), mandatory `## Iteration Log` whenever `repairRoundsUsed > 0` or `status != VERIFIED`, and anti-quitting (`earlyStopOnVerified`, `prematureFormalProofExit`).
- **Native Lean 4 CLI (`HardToVaryCLI` / `hard-to-vary`):**
  - `hard-to-vary check` / `audit <file|-> [--json] [--no-record] [--history <path>]` with pure-Lean privacy-safe local JSONL history logging (`HardToVary.History`, zero report prose/paths/tooling free text/secrets).
  - `hard-to-vary init --mode formal-proof|empirical` emitting ready-to-fill valid report skeletons (proved valid under `HardToVary.Validate.auditReport` via `formalProofTemplate_valid` and `empiricalTemplate_valid`, alongside pure `HardToVary.History` JSONL round-trip and summary count-conservation theorems).
  - `hard-to-vary stats [--history <path>] [--json]` summarizing check counts, modes, statuses, mean repair rounds, early stops, and top error codes.
- **Isolated `intent-first` Specification Package (`specification/`):**
  - Full `lean-intent` (`v0.5.0`) Option A1 sub-package (`Healthy`, `Records`, `Adequacy`, `BlindSecondModel`, `Comparison`, `Refinement`, `Explanations`, `Deliverables`, `Implementations`, `Execution`, `Required`, `OwnersLog`, `spec-check`) proving `O2`, `O2Run`, `O3`, `O4`, `O5`, `OPair`, bidirectional blind comparisons, direct `@rbeauchamp` owner confirmation (`9` counted answers), refinement of all `3` executing functions, compiled IR reachability (`Execution.Read.checkStrict`), `Cone` independence (`49` excluded impl declarations), and axiom hygiene (`830` declarations, standard Lean axioms only).
  - Enforces zero Lean comments (`rbeauchamp/lean-no-comments`) and `regula` (`v0.17.4`, `standard-logical`) across both root and `specification/` packages.
- **Worked Examples, Antigravity Plugin & Hardened Release Pipeline:**
  - Worked reports in `examples/formal-proof/report.md` and `examples/empirical/report.md`.
  - Antigravity plugin bundle (`plugin.json`, `skills/verify-explanation/SKILL.md`, `rules/AGENTS.md`, `assets/logo.svg`, `scripts/hard-to-vary.sh`) with mandatory 3-round bounded repair workflow.
  - Hardened SHA-pinned `.github/workflows/ci.yml` and `.github/workflows/release.yml` (macOS ARM64 + Linux x86_64 binaries, plugin archive, `SHA256SUMS.txt`, SLSA build provenance attestations, zero Python).
