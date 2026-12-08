# Hard to Vary

[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE) [![Lean 4.36.0](https://img.shields.io/badge/Lean-v4.36.0-blue)](lean-toolchain) [![Antigravity Plugin](https://img.shields.io/badge/Antigravity-plugin-0f172a)](plugin.json)

A **Lean-first formal explanation and falsification framework** and **Antigravity plugin** built around David Deutsch's criterion for real scientific knowledge: **a good explanation is hard to vary**.

## Plain-English Overview

Anyone staring at a broken continual-learning agent, a mysterious production failure, or a failed experiment can point to six suspicious lines and invent a fluent story that fits what already happened. Fluent stories are cheap—and dangerously misleading, because they can send engineers down months of wasted proof or implementation debt.

Good explanations are different. As David Deutsch argues in *The Beginning of Infinity*, real explanations reveal how reality actually works, giving us the power to predict, control, and transform the world. Good explanations:

1. **Have reach beyond the original problem** — predicting sharp new observables you did not use to construct them.
2. **Enable reliable error correction** — proving which components carry load and exposing dead weight so fixes close whole defect classes instead of patching symptoms.
3. **Make technology and wealth possible** — turning fragile guesswork into dependable invariants that builders can verify and compose.
4. **Protect against dogma and authority** — letting compilers, formal solvers, and uninspected observations adjudicate claims instead of rhetoric or prestige.

`hard-to-vary` turns those four pillars into a concrete, **Lean-first** verification library (`HardToVary`), a compiled fail-closed report validator (`hard-to-vary check`), and a one-command **Antigravity plugin** (`verify-explanation`) gated strictly to **mission-critical explanations** (so routine code edits incur zero overhead).

---

## Quick Install (1 Step — Antigravity Plugin)

```sh
agy plugin install https://github.com/rbeauchamp/hard-to-vary
```

Installing globally performs a one-time shallow clone into `~/.gemini/config/plugins/hard-to-vary/` and makes the `/verify-explanation` skill and mission-critical trigger rule available immediately across Antigravity CLI (`agy`), App, and IDE sessions.

### Updating

Antigravity does not auto-update plugins installed from a GitHub URL. To upgrade to a newer release, reinstall manually:

```sh
agy plugin uninstall hard-to-vary && agy plugin install https://github.com/rbeauchamp/hard-to-vary
```

### Validate Before Installing

```sh
agy plugin validate --strict https://github.com/rbeauchamp/hard-to-vary
```

### Installing or Building the Native Lean 4 CLI & Library

Once `v0.1.0` releases are published, `scripts/hard-to-vary.sh` automatically resolves an installed binary, downloads the SHA-256-verified prebuilt release binary (`darwin-arm64` or `linux-x86_64`), or falls back to `lake build --wfail hard-to-vary` when Lean 4 (`leanprover/lean4:v4.36.0`) is installed.

Lean 4 projects (such as [`rbeauchamp/acorn`](https://github.com/rbeauchamp/acorn)) can also depend directly on `HardToVary` in `lakefile.toml` to import kernel-checked explanation obligation types (`ExplanatoryFramework`, `HardToVaryExplanation`, `CodePremiseCert`, and structural theorems) without pulling in Mathlib or specification dependencies.

### CLI Quick Reference

```sh
# Print a ready-to-fill valid report skeleton
scripts/hard-to-vary.sh init --mode formal-proof > report.md
scripts/hard-to-vary.sh init --mode empirical > report.md

# Audit a report fail-closed (also accepts '-' for stdin, --json, --no-record, --history <path>)
scripts/hard-to-vary.sh check examples/formal-proof/report.md
scripts/hard-to-vary.sh check examples/empirical/report.md --json

# View privacy-safe local verification statistics (zero report prose, paths, or secrets stored)
scripts/hard-to-vary.sh stats
scripts/hard-to-vary.sh stats --json
```

See worked examples in [examples/formal-proof/report.md](examples/formal-proof/report.md) and [examples/empirical/report.md](examples/empirical/report.md).

---

## How It Works: Two-Mode Routing & Five Obligations

Not every domain should be verified the same way—mirroring the classic distinction between **Verification** (*"Did we build it right?"*) and **Validation** (*"Did we build the right thing / how does reality behave?"*). Forcing an SMT solver to prove a 500,000-step stochastic average from thousands of lines of code invites the **Surrogate-Model Mirage**—proving `VERIFIED 5/5` inside a simplified toy cartoon while hiding the real mismatch inside assumptions.

`hard-to-vary` therefore routes every mission-critical explanation into one of two explicit modes (full specification in [SPEC.md](SPEC.md)):

| Mode | Target Domains | How the Five Obligations Are Discharged |
| :--- | :--- | :--- |
| **`FORMAL_PROOF` (Mode A — Verification)** | Discrete logic, Lean 4 proofs, static auditors, security & trust boundaries, state machines | Direct mechanical verification (Lean 4, Z3, TLA+) over the real semantics: **Consistency** (witness model), **Adequacy** (kernel proof / `unsat`), **Minimality** (countermodels for every $H' \subsetneq H$), **Local Rigidity** (countermodels under non-trivial $\delta$-perturbations), and **Non-Trivial Reach** (novel $O_{\text{novel}}$ entailed by $H$ but not by $O$). |
| **`EMPIRICAL` (Mode B — Validation)** | Continual-learning agents (e.g., OaK / Alberta Plan diagnostics), stochastic simulations, physical/empirical traces | Explicitly forbids toy surrogate `5/5` shortcuts. **Machine-checks every code-level premise** against real source code (zero unverified hand arithmetic), discharges **Minimality** via Halpern–Pearl counterfactual interventions or equal-budget subtractive ablations, probes **Local Rigidity** via pre-registered perturbation sweeps, and requires **Non-Trivial Reach ($O_{\text{novel}}$)** checked on held-out uninspected observables. |

Both modes enforce:

- **Locked Phase-1 Framework ($\mathcal{F}$):** Never weaken $\Gamma$, drop observations from $O$, or neuter $\delta$ during repair.
- **Mandatory 3-Round Bounded Repair & Anti-Quitting Gate:** On any failing required check, agents MUST iterate up to 3 repair rounds and record the trace in `## Iteration Log`. Executed non-`VERIFIED` `FORMAL_PROOF` reports must exhaust `3/3` repair rounds or declare `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER`, while `EMPIRICAL` reports finish cleanly once all mandatory empirical checks pass. Any undischarged obligation forces `STATUS: PARTIAL` or `STATUS: FAILED` with raw failing goals or counterexamples preserved verbatim.
- **Strict Mission-Critical Trigger Gate (`rules/AGENTS.md`):** Activates only for post-diagnostic scientific autopsies, pre-formalization discovery/clearance packages, trust-boundary/soundness/security root-cause analyses, or explicit `/verify-explanation` invocations.

---

## Lean-First Verification Stack

Every Lean 4 artifact in `rbeauchamp/hard-to-vary` adheres to the strictest verification toolset (`test_policy: forbid`—zero unit tests substituted for proofs):

- **Kernel-Checked Core (`HardToVaryCore`):** Pure Lean `v4.36.0` definitions and theorems with zero Mathlib dependency, linted under [`rbeauchamp/regula`](https://github.com/rbeauchamp/regula) (`standard-logical`: zero `sorry`, custom axioms, panics, `partial`, or `unsafe`).
- **Intent-First Isolated Specifications (`specification/`):** Standalone Lake sub-package using [`rbeauchamp/lean-intent`](https://github.com/rbeauchamp/lean-intent) (`O1–O5`, `OPair`, interim degenerate/attack proofs for composite types, independent bidirectional blind second-model comparisons, direct owner `OwnersLog` confirmation, `Cone`, `Implementation`, `Required`, `Execution.Read.checkStrict`, and axiom auditing via `lake exe spec-check`—see [specification/README.md](specification/README.md)) so the shipped `hard-to-vary` binary carries zero specification dependency weight.
- **Zero Lean Comments (`rbeauchamp/lean-no-comments`):** Enforces `0` comments across all four Lean comment forms (`--`, `/- -/`, `/-- -/`, `/-! -/`) in both root and `specification/` workspaces.
- **Zero Python in the Shipped Package:** Core library, CLI, history/stats engine, and plugin installer use Lean 4 and POSIX `sh` exclusively.

---

## Trusted Computing Base and Boundaries

`hard-to-vary` makes explicit what is proved versus what stays assumed:

- **Proved (`HardToVaryCore` + `specification/`):** Structural properties of the five explanation obligations (`HardToVary.Obligations`), closed-subset YAML header parsing (`parseHeader`), closed Markdown section extraction (`parseSections`), and fail-closed `FORMAL_PROOF` / `EMPIRICAL` + anti-quitting report validation invariants (`validateReport`).
- **Proved (`HardToVaryCLI`):** Template validity of `formalProofTemplate` and `empiricalTemplate` under `HardToVary.Validate.auditReport` (`formalProofTemplate_valid`, `empiricalTemplate_valid`), JSONL history entry single-line/round-trip invariants (`parseEntryLine_formatEntryJson`, `parseEntryLine_entryFromOk`, `parseEntryLine_entryFromError`, `parseHistoryContent_formatHistoryLines`), and `summarizeHistory` count-conservation invariants.
- **Trusted Computing Base (Assumed / Open Proof Obligations):** Lean `v4.36.0` kernel and standard axioms (`propext`, `Classical.choice`, `Quot.sound`), the thin `HardToVaryCLI` I/O, argument-dispatch, and JSON/text output-formatting shell (`HardToVary.{History,CLI,Main}`), the POSIX `sh` release launcher (`scripts/hard-to-vary.sh`), Antigravity's plugin loader, and the factual integrity of external empirical outputs pasted into `EMPIRICAL` reports.

---

## Harness Support & Community Contributions

`hard-to-vary` currently ships first-class plugin packaging for **Antigravity (`agy`)**. Its formal specification ([SPEC.md](SPEC.md)), Lean 4 library, and compiled `hard-to-vary` CLI are completely harness-agnostic—community pull requests adding adapters for other coding-agent harnesses or scientific domains are warmly welcome under [CONTRIBUTING.md](CONTRIBUTING.md).

## License & Governance

- Licensed under the [MIT License](LICENSE).
- Security & soundness reporting: [SECURITY.md](SECURITY.md)
- Contributing & formal engineering standards: [CONTRIBUTING.md](CONTRIBUTING.md)
- Governance & Code of Conduct: [GOVERNANCE.md](GOVERNANCE.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
