# Contributing to Hard to Vary

## Plain-English Overview

`hard-to-vary` exists to hold mission-critical explanations to the highest practical mathematical and scientific standard—and to hold its own codebase to that same standard. Because `plugin.json` sits at the repository root (and `agy plugin validate --strict` rejects a repository-root `AGENTS.md` alongside `plugin.json`), this file is the authoritative engineering and coding-agent guide for contributing to `rbeauchamp/hard-to-vary`.

## Core Invariants to Preserve

Every pull request must uphold all seven invariants:

1. **Lean-first formal core (`verify.tests_as_evidence.policy: forbid`):** Pure decision logic belongs in `HardToVaryCore` (zero Mathlib, Lean `v4.36.0`) backed by machine-checked Lean 4 proofs—never unit, scenario, or property tests substituted as correctness evidence.
2. **Strict `rbeauchamp/regula` linting:** `lake build --wfail` and `env -u REGULA_FULL lake lint` (`standard-logical`) must pass cleanly across both root (`HardToVaryCore`) and `specification/` (`HardToVarySpecification`) with zero `sorry`, custom axioms, panics, `partial`, `unsafe`, or `while`/`repeat`.
3. **Intent-first specifications (`rbeauchamp/lean-intent`):** All decision-bearing contracts live in the isolated `specification/` sub-package (`O1–O5`, `OPair`, degenerate/trivial-witness verdicts, independent blind second-model comparison, owner-confirmed restatements in `OwnersLog`, `Cone`, `Implementation`, `Required`, and `Execution.Read.checkStrict`) so the shipped runtime binary carries zero `lean-intent` dependency weight. Follow `intent-first` Steps 1–4 before modifying or adding contract behavior in Step 5.
4. **Zero Lean comments (`rbeauchamp/lean-no-comments`):** `no-comments check` must report `0` comments and `0` lines across all four Lean comment forms (`--`, `/- -/`, `/-- -/`, `/-! -/`) in both root and `specification/` workspaces against `comment-ratchet.json` (`[]`). Put documentation in `README.md`, `SPEC.md`, `specification/README.md`, and `docs/`.
5. **Zero Python in the shipped package:** Keep the repository Lean 4 + POSIX `sh` + Markdown/JSON/SVG only. External tools (Python, Z3, C/Rust) may be used by end users during Mode-B subject-domain investigations outside this repository, never as a duplicate implementation inside `hard-to-vary`.
6. **Strict Antigravity plugin validity:** `agy plugin validate --strict .` must exit `0` with zero errors or warnings. Do **not** add a repository-root `AGENTS.md`; keep the portable mission-critical trigger rule in `rules/AGENTS.md` (without YAML frontmatter) and repository engineering instructions here in `CONTRIBUTING.md`.
7. **Supply-chain & Git hygiene:** GPG-signed commits, Conventional Commit squash PR titles (`type(scope)!: summary`), zero AI `Co-Authored-By:` trailers, single-line GitHub prose paragraphs/list items, 40-hex SHA-pinned GitHub Actions with `persist-credentials: false`, and explicit minimal `permissions:`.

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

## Community Harness & Domain Adapters

Contributions adding adapters for additional coding-agent harnesses or worked examples in new scientific and engineering domains are welcome! Open an issue first to align on placement and invariants so the core remains compact, zero-dependency, and fail-closed.

## Documentation SSOT Ownership Map

To prevent prose duplication and drift across releases, each documentation file owns one distinct responsibility and links rather than copies material owned elsewhere:

| File | Authoritative Scope (SSOT) |
| :--- | :--- |
| [README.md](README.md) | Plain-English landing overview, 1-step Antigravity plugin install/update, default `/verify-explanation` usage, and outbound links |
| [SPEC.md](SPEC.md) | Normative protocol, four mathematical instruments, two-mode routing, closed report grammar, CLI reference, Lean verification stack, and Trusted Computing Base |
| [GOVERNANCE.md](GOVERNANCE.md) | Maintainer authority, contribution roles, decision-making, branch protection, and release governance |
| [rules/AGENTS.md](rules/AGENTS.md) | Compact always-loaded mission-critical activation gate and brief mode/CLI pointers (no YAML frontmatter) |
| [skills/verify-explanation/SKILL.md](skills/verify-explanation/SKILL.md) | Active step-by-step agent execution workflow for running an audit and validating the report |

## Security & Conduct

- Report security or soundness vulnerabilities privately per [SECURITY.md](SECURITY.md).
- Participate respectfully under [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
