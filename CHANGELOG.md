# Changelog

All notable changes to `hard-to-vary` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-09

### Added

- **Multi-Repo CLI Telemetry Attribution (`#5`, `#8`):** Added optional `--project <name>` to `hard-to-vary check` and `hard-to-vary audit` routed through `HardToVary.History.sanitizeProjectName` with fail-closed missing, blank, flag-like, and duplicate `--project`/`--history` validation backed by Lean parser theorems (`HardToVary/CLI.lean`), preserving cwd-basename fallback when omitted.
- **Local Pipeline Parity & Fast-Path Configuration (`#4`, `#8`):** Added repository-root `no-comments.pin` (`lean-no-comments` `v0.6.0` with pinned `darwin-arm64` and `linux-x86_64` SHA-256 digests) shared by `.github/workflows/ci.yml` and `.no-mistakes.yaml`, lockfile-pinned `build_outputs` caching, an `8GiB` `heavy_steps.verify` admission bound, local SHA-256-verified `no-comments` check/inventory parity, and strictly scoped `verify.no_surface_fast_path` for pure specification proofs and plain Markdown docs.

### Changed

- **Documentation SSOT & Workflow Alignment (`#2`, `#8`):** Streamlined `README.md` into a 1-step Antigravity plugin guide, consolidated the normative protocol, four mathematical instruments, CLI reference, Lean verification stack, and Trusted Computing Base into `SPEC.md`, added the Documentation SSOT Ownership Map to `CONTRIBUTING.md`, trimmed `rules/AGENTS.md` to a compact trigger gate, aligned `skills/verify-explanation/SKILL.md` (including Phase 4 `--project <repo>` guidance), and added `@richardzip` across all `.github/CODEOWNERS` entries.

### Fixed

- **Empirical Starter Template Completeness (`#6`, `#8`):** Added the `## Local Rigidity` placeholder section between `## Minimality` and `## Novel Reach` in `hard-to-vary init --mode empirical` (`HardToVary.CLI.empiricalTemplateSections`) with updated Lean validity and membership proofs (`empiricalTemplateSections_plain`, `empiricalTemplate_includes_localRigidity`, `empiricalTemplate_valid`).
- **Cold-Start Prebuilt Launcher & Release Archive Hygiene (`#7`, `#8`):** Updated `scripts/hard-to-vary.sh` to fall back to versioned HTTPS `SHA256SUMS.txt` with fail-closed SHA-256 verification and authenticated `gh attestation verify` when `scripts/release-checksums.txt` is absent, hardened cache staging against symlinks/non-regular paths, blocked automatic `lake build` inside installed plugin directories unless `HARD_TO_VARY_ALLOW_PLUGIN_BUILD=1`, and hardened `.github/workflows/release.yml` with `COPYFILE_DISABLE=1`, AppleDouble (`._*`) checks, and bundled `scripts/release-checksums.txt` verification inside release plugin tarballs.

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
