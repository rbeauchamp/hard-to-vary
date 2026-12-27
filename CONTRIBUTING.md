# Contributing to Hard to Vary

## Plain-English Overview

`hard-to-vary` exists to hold mission-critical explanations to the highest practical mathematical and scientific standard—and to hold its own codebase to that same standard. Because `plugin.json` sits at the repository root (and `agy plugin validate --strict` rejects a repository-root `AGENTS.md` alongside `plugin.json`), this file is the authoritative engineering and coding-agent guide for contributing to `rbeauchamp/hard-to-vary`.

## Core Invariants to Preserve

Every pull request must uphold all seven invariants:

1. **Lean-first formal core (`verify.tests_as_evidence.policy: forbid`):** Pure decision logic belongs in `HardToVaryCore` (zero Mathlib, Lean `v4.37.1`) backed by machine-checked Lean 4 proofs—never unit, scenario, or property tests substituted as correctness evidence.
2. **Strict `rbeauchamp/regula` linting:** `lake build --wfail` and `env -u REGULA_FULL lake lint` (`standard-logical`) must pass cleanly across both root (`HardToVaryCore`) and `specification/` (`HardToVarySpecification`) with zero `sorry`, custom axioms, panics, `partial`, `unsafe`, or `while`/`repeat`.
3. **Intent-first specifications (`rbeauchamp/lean-intent` `v0.9.0`, opt-in confirmation mode):** All decision-bearing contracts live in the isolated `specification/` sub-package (`O1–O5`, `OPair`, degenerate/trivial-witness verdicts, independent blind second-model comparison, `Cone`, `Implementation`, package-scoped `Required`, and `Execution.Read.checkStrict`) so the shipped runtime binary carries zero `lean-intent` dependency weight. Human owner confirmations live honestly in [specification/confirmation.md](specification/confirmation.md), tracking issues, and Git history rather than an in-Lean `OwnersLog` (`specification/tools/check.lean` rejects any re-introduced `OwnersLog` declaration fail-closed). Update specification records, adequacy proofs, independent blind comparisons, and refinement proofs alongside contract changes, label agent-derived refinements honestly without mandatory confirmation stops, and never synthesize or rewrite human owner attributions.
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

## Peer Review & Dependency Hygiene

Collaborators ([@rbeauchamp](https://github.com/rbeauchamp) and [@richardzip](https://github.com/richardzip) via [`.github/CODEOWNERS`](.github/CODEOWNERS), `* @rbeauchamp @richardzip`) follow the peer review, attribution, and escalation rules owned by [GOVERNANCE.md](GOVERNANCE.md):

- **Peer review & escalation:** Routine fixes, proofs, specifications, docs, dependency bumps, and release prep converge through automated `@rbeauchamp` <-> `@richardzip` peer review and `gh pr merge --auto --squash` under the `1`-approval `main` ruleset with zero path-based locks. Pause for human owners **only** on the three boundaries in [GOVERNANCE.md](GOVERNANCE.md#human-owner-escalation-boundaries) (un-revertible leak/loss doors, weakening verification/proof/security guarantees, or `>= 2`-round peer deadlock), and follow [Honest Attribution](GOVERNANCE.md#honest-attribution) (zero synthetic owner quotes; label agent-derived refinements honestly without mandatory confirmation stops).
- **Gated PRs, auto-merge, and releases:** Validate every PR through [`.no-mistakes.yaml`](.no-mistakes.yaml) or [`.vandv.yaml`](.vandv.yaml) on a feature branch, request peer review (`gh pr edit <num> --add-reviewer <peer>`), and arm `gh pr merge --auto --squash` under the `main` ruleset. Never push directly to `main`, never use `gh pr merge --admin`, and never push unreviewed `v*` tags (land the reviewed, CI-green version + [CHANGELOG.md](CHANGELOG.md) PR first; no separate human sign-off is required).
- **Author & reviewer contracts:** On `CHANGES_REQUESTED`, address findings on the feature branch, re-validate and push, and reply citing the updated commit SHA and checks before re-requesting review. Reviewers verify changes from primary evidence (live diff, files, executed checks) bound to the exact PR head SHA before approving.
- **Upstream dependency upgrades (`regula`, `lean-intent`, `lean-no-comments`):** Pin immutable GPG-signed SemVer tags (verified lockfile SHAs or `no-comments.pin` SHA-256 digests), include an upstream diff review in the PR confirming zero soundness, security, TCB, or gate regressions, and re-run the full verification gate.
- **Isolation & GitHub Markdown hygiene:** Coordinate strictly through GitHub and authorized peer messaging—never inspect or mutate another collaborator's local checkout, state directory, or running processes. Keep public GitHub text free of private/org identifiers, secrets, machine-local paths, and AI `Co-Authored-By:` trailers, with one line per paragraph and list item.

## Community Harness & Domain Adapters

Contributions adding adapters for additional coding-agent harnesses or worked examples in new scientific and engineering domains are welcome! Open a pull request (or issue) to align on placement and invariants so the core remains compact, zero-dependency, and fail-closed.

## Documentation SSOT Ownership Map

To prevent prose duplication and drift across releases, each documentation file owns one distinct responsibility and links rather than copies material owned elsewhere:

| File | Authoritative Scope (SSOT) |
| :--- | :--- |
| [README.md](README.md) | Plain-English landing overview, 1-step Antigravity plugin install/update, default `/verify-explanation` usage, and outbound links |
| [INTENT.md](INTENT.md) | Project intent, confirmed owner contract, formal vs. empirical routing rationale, TCB honesty commitment, and Radical Simplicity principles |
| [SPEC.md](SPEC.md) | Normative protocol, four mathematical instruments, two-mode routing, closed report grammar, CLI reference, Lean verification stack, and Trusted Computing Base |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contributor and coding-agent guide, core invariants, local verification commands, operational collaborator PR/dependency workflow, and this ownership map |
| [GOVERNANCE.md](GOVERNANCE.md) | Peer review and auto-merge policy, human-owner escalation boundaries, honest attribution, technical invariants, dependency pinning, and release rules |
| [rules/AGENTS.md](rules/AGENTS.md) | Compact always-loaded mission-critical activation gate and brief mode/CLI pointers (no YAML frontmatter) |
| [skills/verify-explanation/SKILL.md](skills/verify-explanation/SKILL.md) | Active step-by-step agent execution workflow for running an audit and validating the report |

## Security & Conduct

- Report security or soundness vulnerabilities privately per [SECURITY.md](SECURITY.md).
- Participate respectfully under [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
