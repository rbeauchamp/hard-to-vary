# Changelog

All notable changes to `hard-to-vary` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.0] - 2026-12-20

### Added

- **Project Intent & Radical Simplicity Document (`INTENT.md`):** Added root `INTENT.md` documenting `hard-to-vary`'s plain-English purpose, Formal Proof vs. Empirical routing rationale, Trusted Computing Base honesty commitment, confirmed owner intent (`specification/confirmation.md`), and Radical Simplicity principles, linked from `README.md` and registered in `CONTRIBUTING.md`'s Documentation SSOT Ownership Map.

### Changed

- **Lean 4 `v4.37.1` & Pinned Verification Dependency Upgrades (`#36`):** Upgraded root and `specification/` toolchains from Lean `v4.36.0` to `v4.37.1` (including SHA-256-verified CI archives in `.github/actions/install-lean/action.yml`, worked examples, and docs), upgraded `rbeauchamp/regula` (`v0.17.4` -> `v0.20.1`), `rbeauchamp/lean-intent` (`v0.7.0` -> `v0.9.0`), and `rbeauchamp/lean-no-comments` (`v0.6.0` -> `v0.7.1` via `no-comments.pin`), enabled `linter.unusedVariables.analyzeTactics = true`, added explicit Tier-2 `RG3010` barrel re-export allowlists (`.regula-allow.json`, `specification/.regula-allow.json`), and removed unused direct imports and updated proofs across `HardToVary/` and `specification/` (`lake exe spec-check` auditing `1055` specification declarations and `1460` CLI declarations).
- **Opt-In `lean-intent v0.7.0`, `OwnersLog` Retirement & Shared Collaborator Governance (`#29`, `#30`):** Adopted `rbeauchamp/lean-intent` `v0.7.0` opt-in confirmation mode (subsequently upgraded to `v0.9.0` in `#36`), retired `specification/HardToVarySpecification/OwnersLog.lean` and `OwnersLogEntries.lean` (14,319 lines) into Git history, replaced `Confirmation.Read.check` in `specification/tools/check.lean` with a fail-closed retired-`OwnersLog` guard and package-scoped `Required.Read.check` via `Required.lakePackageId` (preserving 100% of `Cone`, `CodeAudit`, `Implementation`, `Required`, `Execution.Read.checkStrict`, and axiom checks), preserved verbatim `2026-12-08` confirmations in `specification/confirmation.md`, and aligned `GOVERNANCE.md` and `CONTRIBUTING.md` with honest attribution and immutable signed-tag dependency pinning.
- **Simplified Governance, `CODEOWNERS` & Escalation Rules (`#33`):** Simplified `.github/CODEOWNERS` to a single wildcard entry (`* @rbeauchamp @richardzip`) and streamlined `GOVERNANCE.md`, `CONTRIBUTING.md`, and `specification/confirmation.md` to rely on automated `@rbeauchamp` <-> `@richardzip` peer review with `gh pr merge --auto --squash` without path locks, reserving human-owner escalation strictly for un-revertible leak/loss doors, weakening verification, proof, or security guarantees, or `>= 2`-round peer deadlocks.

### Fixed

- **Enclosing Git Repository Resolution When `--project` Is Omitted (`#35`):** Added pure verified `HardToVary/Project.lean` (`HardToVary.Project`: `extractRepoFromGitCommonDir`, `extractRepoFromRemoteUrl`, `deriveDefaultProjectName`, and soundness, safety, idempotence, and non-leak theorems re-exported via `HardToVary`) and updated `HardToVary/History.lean`, `SPEC.md`, `skills/verify-explanation/SKILL.md`, and `specification/README.md` so omitted `--project` resolves the enclosing Git repository name via `git rev-parse --path-format=absolute --git-common-dir` (with `GIT_OPTIONAL_LOCKS=0` and `GIT_TERMINAL_PROMPT=0`), falling back to `remote.origin.url` for bare repos/submodules without emitting hostnames, owners, or credentials, and cleanly to sanitized cwd basename outside Git.
- **Fail-Closed Launcher `--version` Parity Check (`#31`):** Hardened `scripts/hard-to-vary.sh` and `SPEC.md` §4.4 to read and validate the SemVer version from `plugin.json` fail-closed before probing candidates and require `"$bin" --version` (`stdin` redirected from `/dev/null` with recursion guard) to match `hard-to-vary <version> (*` across local `.lake/build/bin`, `PATH`, cache, downloaded release binaries, and locally rebuilt binaries, falling through with a `stderr` notice on version mismatch.

## [0.3.0] - 2026-12-11

### Added

- **Active Falsification Probes, Steelman Rivals & Refutation Theorems (`#14`, `#15`):** Added `ExplanatoryFramework.RefutedBy`, `ExplanatoryFramework.SeparatesRivals`, `not_entails_of_refutedBy`, `not_adequate_of_refutedBy_target`, and `rivals_separated_not_both_entail` in `HardToVary/Obligations.lean` (zero axioms), and updated `SPEC.md`, `rules/AGENTS.md`, `skills/verify-explanation/SKILL.md`, and `examples/formal-proof/report.md` to require Steelman / Existing-Sufficiency Rivals ($H_0$) and representation/order perturbations on `FORMAL_PROOF` audits plus executed active pre-verdict boundary-falsification probes inside `## Falsification Protocol` on all `EXECUTED: true` reports.

### Changed

- **Deutsch & Popper Terminology Alignment (`#12`):** Aligned `README.md` and `SPEC.md` terminology with Deutsch's hard-to-vary criterion and Popperian falsification framing while preserving the closed protocol and SSOT boundaries.

### Fixed

- **Release `no-comments.pin` Parity & Attestation Host Pinning (`#10`, `#11`):** Updated `.github/workflows/release.yml` to parse and validate `no-comments.pin` (`VERSION`, `DARWIN_ARM64_SHA256`, `LINUX_X86_64_SHA256`) with strict host/architecture matching and `--max-time 120`, and pinned `gh attestation verify` in `scripts/hard-to-vary.sh` with `--hostname github.com`.
- **SLSA Signer/Source-Ref Pinning, CLI IO Errors, Templates & `spec-check` CLI Coverage (`#16`, `#17`, `#18`, `#19`, `#20`):** Pinned `scripts/hard-to-vary.sh` (`SPEC.md` §4.4) `gh attestation verify` to `--signer-workflow "rbeauchamp/hard-to-vary/.github/workflows/release.yml"`, `--source-ref "refs/tags/v$VERSION"`, and `--deny-self-hosted-runners`; wrapped stdin reads (`-`) in `HardToVary.CLI.readInput` and matched `IO.Error.noFileOrDirectory` directly in `HardToVary.History.loadHistoryStats` so permission, symlink-loop, and non-directory parent IO errors (`EACCES`, `ELOOP`, `ENOTDIR`) are not masked as empty history; updated `hard-to-vary init` `.falsificationProtocol` placeholders and `examples/empirical/report.md` with `(a) Executed Active Falsification Probe(s)` and `(b) Open External Falsifier`; and extended `specification/tools/check.lean` (`checkCliAxioms`) to audit `HardToVary.History` and `HardToVary.CLI` theorems and fail closed on missing audit targets or `.axiomInfo`/`.opaqueInfo` declarations.
- **Report Parser, Strict RFC 8259 JSONL `stats`, Terminal Sanitization & Full `spec-check` Audit (`#21`, `#22`, `#23`, `#24`, `#25`, `#26`):** Replaced binary fence tracking in `HardToVary/Sections.lean` with a latching 3-state `FenceState` (`outside`, `inside ticks`, `invalid`) rejecting malformed or 1–3 space indented closing fences, 1–3 space indented opening backtick fences, and 0–3 space indented tilde (`~~~`) fences while preserving 4+ space indented code blocks and shorter nested backtick fences, and rejecting 1–3 space indented `## ` headings and 0–3 space indented tab-separated or bare `##` lines as `unknownHeading`; hardened `HardToVary/History.lean` with a strict RFC 8259 JSONL object/string/number parser (rejecting trailing commas, duplicate/unknown keys, leading zeros, unescaped `< 0x20` control characters, and lone/invalid UTF-16 surrogates while decoding valid surrogate pairs), bounded counts, sanitized `project` names, closed `error_code` allowlist, and `verdict`/`error_code` consistency; rejected C0 (`0x00`–`0x1F`) and DEL (`0x7F`) control characters in `TOOLING` and rejected whitespace/control-character-only section bodies and `--project`/`--history` flag values while sanitizing single-line text-mode `stderr` diagnostics and `top_error_codes` to printable ASCII (`sanitizeTerminalText`, `formatStderrDiagnostic`); synchronized `specification/` (`Adequacy`, `Healthy`, `Records`, `Explanations`, `Refinement`, `OwnersLogEntries`) and extended `specification/tools/check.lean` to import `HardToVary.Main` and audit both `.defnInfo` and `.thmInfo` declarations across `HardToVary.{History,CLI,Main}` against standard Lean axioms only.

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
