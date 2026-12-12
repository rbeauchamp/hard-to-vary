# Contributing to Hard to Vary

## Plain-English Overview

`hard-to-vary` exists to hold mission-critical explanations to the highest practical mathematical and scientific standard—and to hold its own codebase to that same standard. Because `plugin.json` sits at the repository root (and `agy plugin validate --strict` rejects a repository-root `AGENTS.md` alongside `plugin.json`), this file is the authoritative engineering and coding-agent guide for contributing to `rbeauchamp/hard-to-vary`.

## Core Invariants to Preserve

Every pull request must uphold all seven invariants:

1. **Lean-first formal core (`verify.tests_as_evidence.policy: forbid`):** Pure decision logic belongs in `HardToVaryCore` (zero Mathlib, Lean `v4.36.0`) backed by machine-checked Lean 4 proofs—never unit, scenario, or property tests substituted as correctness evidence.
2. **Strict `rbeauchamp/regula` linting:** `lake build --wfail` and `env -u REGULA_FULL lake lint` (`standard-logical`) must pass cleanly across both root (`HardToVaryCore`) and `specification/` (`HardToVarySpecification`) with zero `sorry`, custom axioms, panics, `partial`, `unsafe`, or `while`/`repeat`.
3. **Intent-first specifications (`rbeauchamp/lean-intent` `v0.7.0`, opt-in confirmation mode):** All decision-bearing contracts live in the isolated `specification/` sub-package (`O1–O5`, `OPair`, degenerate/trivial-witness verdicts, independent blind second-model comparison, `Cone`, `Implementation`, package-scoped `Required`, and `Execution.Read.checkStrict`) so the shipped runtime binary carries zero `lean-intent` dependency weight. Human owner confirmations live honestly in [specification/confirmation.md](specification/confirmation.md), tracking issues, and Git history rather than an in-Lean `OwnersLog` (`specification/tools/check.lean` rejects any re-introduced `OwnersLog` declaration fail-closed). Follow `intent-first` Steps 1–4 before modifying or adding contract behavior in Step 5, and never synthesize or rewrite owner attributions.
4. **Zero Lean comments (`rbeauchamp/lean-no-comments`):** `no-comments check` must report `0` comments and `0` lines across all four Lean comment forms (`--`, `/- -/`, `/-- -/`, `/-! -/`) in both root and `specification/` workspaces against `comment-ratchet.json` (`[]`). Put documentation in `README.md`, `SPEC.md`, `specification/README.md`, and `docs/`.
5. **Zero Python in the shipped package:** Keep the repository Lean 4 + POSIX `sh` + Markdown/JSON/SVG only. External tools (Python, Z3, C/Rust) may be used by end users during Mode-B subject-domain investigations outside this repository, never as a duplicate implementation inside `hard-to-vary`.
6. **Strict Antigravity plugin validity:** `agy plugin validate --strict .` must exit `0` with zero errors or warnings. Do **not** add a repository-root `AGENTS.md`; keep the portable mission-critical trigger rule in `rules/AGENTS.md` (without YAML frontmatter) and repository engineering instructions here in `CONTRIBUTING.md`.
7. **Supply-chain & Git hygiene:** GPG-signed commits, Conventional Commit squash PR titles (`type(scope)!: summary`), zero AI `Co-Authored-By:` trailers, single-line GitHub prose paragraphs/list items, 40-hex SHA-pinned GitHub Actions with `persist-credentials: false`, explicit minimal `permissions:`, and immutable GPG-signed SemVer release tag pinning for `regula`, `lean-intent`, and `lean-no-comments`.

## Local Verification Commands

Before opening a pull request, verify:

```sh
# 1. Antigravity plugin strict validation
agy plugin validate --strict .

# 2. Shell launcher syntax and ShellCheck
sh -n scripts/hard-to-vary.sh
shellcheck scripts/hard-to-vary.sh

# 3. Lean core, Regula lint, CLI, shipped examples, isolated specification, and zero-comment check
lake build --wfail
env -u REGULA_FULL lake lint
lake build --wfail HardToVaryCLI
lake build --wfail hard-to-vary
./.lake/build/bin/hard-to-vary check --no-record examples/formal-proof/report.md
./.lake/build/bin/hard-to-vary check --no-record examples/empirical/report.md
(cd specification && lake build --wfail && env -u REGULA_FULL lake lint && lake build --wfail spec-check && lake exe spec-check)
no-comments check
```

## Shared Collaborator Protocol & Dependency Hygiene

Collaborators ([@rbeauchamp](https://github.com/rbeauchamp) and [@richardzip](https://github.com/richardzip) in [`.github/CODEOWNERS`](.github/CODEOWNERS)) follow the Shared Collaborator Protocol whose authority and Hard-Stop rules are owned by [GOVERNANCE.md](GOVERNANCE.md#shared-collaborator-protocol):

- **Peer convergence vs. Hard-Stop escalation:** Converge as peers on routine fixes, proof/doc updates, and strictly-tightening hardenings without requiring separate owner sign-off when CI and formal checks pass and no Hard-Stop path is touched. Halt immediately—without approving, merging, or pushing autonomous fixes—and wait for explicit **human** owner confirmation ([@rbeauchamp](https://github.com/rbeauchamp)) and **human** peer alignment ([@richardzip](https://github.com/richardzip)) on any Hard-Stop path (`SPEC.md`, `GOVERNANCE.md`, `rules/AGENTS.md`, `.github/CODEOWNERS`, `.no-mistakes.yaml`, security or TCB loosening, private/secret/local-path leak risk, or `>= 2`-round mutual-impasse deadlock).
- **Zero synthetic owner attribution:** Never fabricate, regenerate, backdate, or rewrite human owner confirmations or `by <owner>` / `as owner` attributions; record peer-reviewed tightenings and agent-authored refinements honestly with their pull request and rationale.
- **Gated PRs, peer review, and auto-merge (zero `--admin` bypasses):** Validate every collaborator PR through the repo-local pipeline configured in [`.no-mistakes.yaml`](.no-mistakes.yaml) from an isolated feature branch, explicitly request review from the peer collaborator (`gh pr edit <num> --add-reviewer <peer>`), and arm `gh pr merge --auto --squash` only because `main` enforces required peer approval, resolved review threads, and green CI. Never push directly to `main`, never use `gh pr merge --admin`, and never push unreviewed `v*` release tags (land the atomic release-prep PR via peer review + green CI on `main` first).
- **Author & reviewer contracts:** On `CHANGES_REQUESTED`, address every finding on the feature branch, re-validate and push, and reply on the PR citing the exact updated commit SHA and verified checks before re-requesting review. Reviewers verify changes directly from primary evidence (live diff, modified files, and executed checks) bound to the exact PR head SHA before approving.
- **Upstream dependency upgrades (`regula`, `lean-intent`, `lean-no-comments`):** Pin only immutable GPG-signed SemVer release tags (with verified commit SHAs in `lake-manifest.json` / `specification/lake-manifest.json` or verified SHA-256 checksums in `no-comments.pin`), perform and summarize an explicit upstream diff review between the previous and target tags in the PR description confirming zero soundness, security, TCB, or gate regressions, and re-run the full verification gate.
- **Isolation & public-safe GitHub Markdown hygiene:** Coordinate strictly through GitHub (issues, pull requests, reviews) and authorized peer messaging—never inspect or mutate another collaborator's local checkout, state directory, or running processes. Keep all public GitHub text free of private/organization identifiers, secrets, machine-local home paths, and AI `Co-Authored-By:` trailers, and write each paragraph and list item on a single line with no hard mid-sentence line wraps.

## Community Harness & Domain Adapters

Contributions adding adapters for additional coding-agent harnesses or worked examples in new scientific and engineering domains are welcome! Open an issue first to align on placement and invariants so the core remains compact, zero-dependency, and fail-closed.

## Documentation SSOT Ownership Map

To prevent prose duplication and drift across releases, each documentation file owns one distinct responsibility and links rather than copies material owned elsewhere:

| File | Authoritative Scope (SSOT) |
| :--- | :--- |
| [README.md](README.md) | Plain-English landing overview, 1-step Antigravity plugin install/update, default `/verify-explanation` usage, and outbound links |
| [SPEC.md](SPEC.md) | Normative protocol, four mathematical instruments, two-mode routing, closed report grammar, CLI reference, Lean verification stack, and Trusted Computing Base |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contributor and coding-agent guide, core invariants, local verification commands, operational collaborator PR/dependency workflow, and this ownership map |
| [GOVERNANCE.md](GOVERNANCE.md) | Maintainer and collaborator authority, Shared Collaborator Protocol, Hard-Stop escalation boundaries, branch protection, dependency pinning, and release governance |
| [rules/AGENTS.md](rules/AGENTS.md) | Compact always-loaded mission-critical activation gate and brief mode/CLI pointers (no YAML frontmatter) |
| [skills/verify-explanation/SKILL.md](skills/verify-explanation/SKILL.md) | Active step-by-step agent execution workflow for running an audit and validating the report |

## Security & Conduct

- Report security or soundness vulnerabilities privately per [SECURITY.md](SECURITY.md).
- Participate respectfully under [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
