# Governance

This document defines how `hard-to-vary` is maintained, how decisions are made, and how releases are governed.

## Project Mission and Core Invariants

`hard-to-vary` is a Lean-first formal explanation and falsification framework and Antigravity plugin built around David Deutsch's hard-to-vary criterion for scientific and formal knowledge: explanations that have **Reach**, enable **Reliable Error Correction**, make **Technology and Wealth** possible, and **Protect Against Dogma and Authority**.

All changes must preserve the repository's core invariants documented in [README.md](README.md), [SPEC.md](SPEC.md), and [CONTRIBUTING.md](CONTRIBUTING.md):

- **Lean-first formal core (`test_policy: forbid`):** Pure decision logic lives in `HardToVaryCore` with machine-checked Lean 4 proofs, `regula` (`standard-logical`) linting, `lean-no-comments` (`0` Lean comments across root and `specification/`), and isolated `lean-intent` specifications (`specification/`).
- **Zero Python in the shipped package:** The shipped library, CLI, and Antigravity plugin use Lean 4 and POSIX `sh` only; Python, Z3, or C/Rust stay strictly external as optional subject-domain tools during Mode-B empirical analyses.
- **Root Antigravity plugin compliance:** `agy plugin validate --strict .` passes cleanly (`plugin.json`, `skills/verify-explanation/SKILL.md`, `rules/AGENTS.md`, `assets/logo.svg`, no repository-root `AGENTS.md`).

## Roles and Responsibilities

- **Project Owner and Maintainer:** Richard Beauchamp ([@rbeauchamp](https://github.com/rbeauchamp)) holds repository administration permissions and final authority over project scope, intent confirmations (`OwnersLog`), security boundaries, releases, and governance updates.
- **Contributors:** Anyone participating in issues, reviews, documentation, formal proofs, or pull requests (including community contributions adding support for additional agent harnesses beyond Antigravity) under [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Contributions are licensed under the [MIT License](LICENSE).

## Decision-Making

- **Routine fixes, proof improvements, and documentation:** Reviewed via pull request against all required checks (`lake build --wfail`, `regula`, `specification/` `spec-check`, `no-comments check`, plugin hygiene / local `agy plugin validate --strict`, and CodeQL).
- **Specification changes, new modes, or breaking CLI/schema changes:** Open a GitHub Issue first to align on intent before writing code, following the `intent-first` workflow (`specification/`).
- **Security and soundness vulnerabilities:** Handled privately under [SECURITY.md](SECURITY.md) until a fix is published.

## Branch Protection and Release Authority

- **`main` branch protection:** Enforces GPG-signed commits, linear squash-only history, no force-pushes or deletions, resolved review threads, stale-review dismissal, strict up-to-date required status checks, and CodeQL scanning.
- **Release publication:** Releases follow [Semantic Versioning](https://semver.org/) from GPG-signed `v*` tags on `main`, protected by the `release-tags` tag ruleset and published via [`.github/workflows/release.yml`](.github/workflows/release.yml) with macOS ARM64 (`darwin-arm64`) and Linux x86_64 (`linux-x86_64`) binaries, a plugin archive, `SHA256SUMS.txt`, and build provenance attestations.
