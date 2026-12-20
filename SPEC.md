# Hard-to-Vary Formal Explanation Specification (`v0.4.0`)

This specification defines the normative protocol, mathematical instruments, closed report grammar, CLI reference, Lean verification stack, and Trusted Computing Base for `hard-to-vary`. For a plain-English overview and one-step Antigravity plugin installation, see [README.md](README.md#overview).

---

## 1. Mission-Critical Scope Gate

This protocol is intentionally **not** a default gate for routine edits, typo fixes, or ordinary pull requests. Apply it only when an explanation governs a high-cost, multi-week, scientific, or trust-boundary decision:

1. **Production incidents and complex system autopsies** diagnosing why a service, distributed system, simulation, or learning agent failed before redesigning it.
2. **Trust-boundary, soundness, or security root-cause analyses** establishing why a verifier bypass, proof hole, or security defect happened and why the repair closes the entire defect class.
3. **Costly architecture or pre-formalization discovery claims** explaining *why* a candidate mechanism works, testing whether every component carries causal load, and stating an explicit refuter before investing weeks of engineering or formalization effort.
4. **Explicit user request** (`/verify-explanation`).

---

## 2. Two-Mode Routing & Four Mathematical Instruments

Different systems demand different verification architectures—mirroring the classic engineering distinction between **Verification** (*"Did we build it right?"* — formal proof over exact semantics) and **Validation** (*"Did we build the right thing / how does reality behave?"* — empirical checks against uninspected reality). Forcing an SMT solver to prove a long-horizon stochastic or complex production system invites the **Surrogate-Model Mirage**: building an oversimplified surrogate model, mechanically proving `5/5` inside the surrogate, and hiding the real gap inside assumptions.

`hard-to-vary` draws on **four complementary mathematical instruments**, matched to the domain rather than forced uniformly:

1. **Formal Verification & Abductive/Contrastive Duality (AXp / CXp):** Kernel-checked proofs, witness models, subset-minimal abductive cores, and dual contrastive countermodels where exact semantics can be formalized directly.
2. **Halpern–Pearl Structural Causal Models (SCMs) & Counterfactual Interventions:** Single-defect $do$-interventions and equal-budget subtractive ablations testing whether each retained premise is causally necessary rather than dead weight.
3. **Minimum Description Length (MDL) & Structural Identifiability:** Evaluating two-part complexity $C(H) + C(O \mid H)$ to rule out lookup-table memorization ($H := O$) and running pre-registered perturbation sweeps to expose unidentifiable free parameters.
4. **Diagnostic Rival-Splitting Out-of-Sample Testing:** Stating competing candidate explanations up front and locking at least one sharp prediction $O_{\text{novel}}$ tested against uninspected held-out telemetry or unseen environments to separate $H$ from rival accounts.

### Mode A: `FORMAL_PROOF` (Verification — Discrete, Logical, Static, and Formal Systems)

Use for security boundaries, parsers, protocols, static analyzers, state machines, and formal specifications whose real semantics can be encoded directly in Lean 4, Z3, TLA+, or another formal solver without simplifying away the behavior under study.

All **five obligations** are discharged mechanically over a locked explanatory framework $\mathcal{F} = (\mathcal{L}_{\text{obs}}, \mathcal{L}_{\text{theo}}, \Gamma, O, \mathcal{H}, C, \subsetneq, \delta)$:

1. **Consistency (Witness Model):** $\exists \mathcal{M},\ \mathcal{M} \models \Gamma \cup \{H\}$ (rules out vacuous truth by explosion).
2. **Adequacy (Entailment):** $\Gamma \cup \{H\} \vdash O$ (kernel-checked proof or `unsat` refutation of $\Gamma \cup \{H, \neg O\}$).
3. **Minimality (Zero Dead Weight):** $\forall H' \subsetneq H,\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (countermodels showing no strictly smaller sub-theory entails $O$).
4. **Local Rigidity (Hard to Vary):** $\forall H' \in \delta(H),\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (non-trivial perturbations excluding gauge symmetries break entailment; any surviving free parameter is explicitly flagged).
5. **Non-Trivial Reach (Novelty):** $\exists O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ such that $\Gamma \cup \{H\} \vdash O_{\text{novel}}$, $\Gamma \cup \{O\} \not\vdash O_{\text{novel}}$ (proved via countermodel $\mathcal{M} \models \Gamma \cup \{O, \neg O_{\text{novel}}\}$), and $O_{\text{novel}}$ is non-tautological without increasing $C(H)$.

For `FORMAL_PROOF` defect, soundness, and specification audits, Phase 1 **Competing Rivals** is also mandatory: explicitly state and attempt to prove the **Steelman / Existing-Sufficiency Rival ($H_0$)** (*"existing artifacts already compose to establish the intended claim on its proper domain"*) before claiming a defect or narrowing signatures in place (formalized via `ExplanatoryFramework.SeparatesRivals` and `rivals_separated_not_both_entail`), include **representation and order perturbations** in $\delta$ (for example, valid reordered lists tested against order-sensitive sublist predicates), and check every proposed prose or code resolution option against primary type and invariant definitions.

### Mode B: `EMPIRICAL` (Validation — Production Systems, Simulations, and Stochastic/Empirical Systems)

Use for production services, distributed workloads, simulations, scientific experiments, noisy traces, or adaptive/learning agents where macro-level behavior cannot be derived end-to-end by an SMT solver from the full codebase.

Surrogate-model `VERIFIED 5/5` shortcuts are **explicitly forbidden**. Instead, each obligation is evaluated honestly at the layer where real evidence exists:

1. **Consistency & Code-Level Premises (Machine-Checked):** Every local algebraic, constant, type, or control-flow premise in $H$ is mechanically checked directly against the real executing source code (Lean 4 lemmas or exact AST/arithmetic checks—zero unverified hand arithmetic).
2. **Adequacy (Code-Grounded Mechanism):** Connects the checked code premises to the observed explanandum $O$ while explicitly separating checked code facts from runtime/dynamical projections in the Trusted Computing Base.
3. **Minimality (Halpern–Pearl Counterfactuals / Subtractive Ablations):** Discharged via controlled single-defect $do$-interventions or equal-budget subtractive ablations showing each retained causal premise carries weight and removing dead weight does not tie or beat $H$.
4. **Local Rigidity (Perturbation Sweeps & Identifiability):** Discharged via pre-registered perturbation grids (parameter width, load/scale ladders, precision parity, and boundary-tightness checks) flagging every free parameter that survives perturbation.
5. **Non-Trivial Reach (Rival-Splitting $O_{\text{novel}}$ on Uninspected Observables — Mandatory):** States at least one sharp, quantitative prediction $O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ *not* used to construct $H$ that distinguishes $H$ from named rival hypotheses, and checks it against held-out uninspected telemetry (zero retuning) or unseen environments.

---

## 3. Mandatory Bounded Repair & Fail-Closed Immutability

- **Phase-1 Immutability:** Once $\mathcal{F}$ ($\Gamma$, $O$, $\mathcal{H}$, $C$, $\subsetneq$, $\delta$) is locked, no repair round may weaken $\Gamma$, drop observations from $O$, or trivialize $\delta$ to force a pass.
- **Active Pre-Verdict Falsification Probes:** Before finalizing any executed report (`EXECUTED: true`, in either `FORMAL_PROOF` or `EMPIRICAL` mode), execute at least one deliberate boundary-falsification probe in an isolated disposable copy outside tracked trees (or directly against the executing checker boundary) attempting to *break* $H$'s claimed enforcement scope or boundary—for example, injecting an unused axiom into an imported helper, adding an unpinned file, or passing a boundary-bypass input—and record the raw command and observed outcome in `## Falsification Protocol`. If a probe falsifies $H$ (witnessing `ExplanatoryFramework.RefutedBy`, refuting entailment via `not_entails_of_refutedBy` and adequacy via `not_adequate_of_refutedBy_target`), narrow or revise $H$ within the `0..3` bounded repair loop without weakening locked $\Gamma$, $O$, or $\delta$, and log the revision in `## Iteration Log` before emitting a final verdict.
- **Mandatory Bounded Repair Loop (`0..3` rounds):** When any required check fails or an active falsification probe falsifies $H$, the verifier **MUST** iterate up to `3` bounded repair rounds (fixing proof tactics, syntax, or refining $H$ without weakening $\Gamma$, $O$, or $\delta$) before emitting `PARTIAL` or `FAILED`.
  - In `FORMAL_PROOF` mode, an executed non-`VERIFIED` report is rejected fail-closed (`prematureFormalProofExit`) unless it either exhausted all `3/3` repair rounds or declared an explicit `EARLY_STOP` (`PROVED_IMPOSSIBLE` or `EXTERNAL_BLOCKER`).
  - In `EMPIRICAL` mode, once all mandatory empirical checks (`## Code Premise Checks`, `## Minimality`, `## Novel Reach`, plus Phase 4) pass and $H$ survives the mandatory executed active pre-verdict falsification probe(s) (for `EXECUTED: true` reports), the report finishes cleanly without fake extra loops; if any mandatory empirical check fails or an active falsification probe falsifies $H$, the agent must likewise iterate up to `3` bounded repair rounds before halting.
- **Fail-Closed Rule:** If any obligation remains undischarged after Round `3` (or upon a declared `EARLY_STOP`), the report MUST declare `STATUS: PARTIAL` or `STATUS: FAILED`, record every repair attempt in `## Iteration Log`, preserve every unproved goal, failing counterexample, or falsified prediction verbatim in `## Fail-Closed Diagnosis`, and halt claims of full verification.

---

## 4. Machine-Readable Report Format & CLI (`hard-to-vary`)

Every verified report accepted by `hard-to-vary check` (or its alias `hard-to-vary audit`) MUST conform to the closed-subset grammar below (verified in Lean 4 by `HardToVaryCore` and specified `intent-first` in `specification/`).

### 4.1 Mandatory YAML Status Header

The report MUST begin with a fenced ```` ```yaml ```` block (starting on line 1, closed by ```` ``` ````) containing the six required keys below plus at most one optional key (`EARLY_STOP`), each appearing at most once, in `KEY: value` form with no unknown keys, duplicate keys, or trailing garbage. Normal `VERIFIED` reports use the clean six-key header (omitting `EARLY_STOP`):

```yaml
STATUS: VERIFIED
MODE: FORMAL_PROOF
EXECUTED: true
TOOLING: Lean 4.37.1
OBLIGATIONS_DISCHARGED: 5/5
REPAIR_ROUNDS_USED: 0/3
```

Allowed values:

- `STATUS`: `VERIFIED`, `PARTIAL`, or `FAILED`
- `MODE`: `FORMAL_PROOF` or `EMPIRICAL` (required explicitly in every header; omitting `MODE` is refused fail-closed)
- `EXECUTED`: `true` or `false`
- `TOOLING`: non-empty single-line string without leading/trailing whitespace or C0/DEL control characters (`0x00–0x1F`, `0x7F`) (`none` when `EXECUTED: false`; any case variant of `none` is refused when `STATUS: VERIFIED`)
- `OBLIGATIONS_DISCHARGED`: `<k>/5` where $k \in \{0, 1, 2, 3, 4, 5\}$
- `REPAIR_ROUNDS_USED`: `<r>/3` where $r \in \{0, 1, 2, 3\}$
- `EARLY_STOP` *(optional)*: `PROVED_IMPOSSIBLE` or `EXTERNAL_BLOCKER` (omitted on normal `VERIFIED` reports; forbidden when `STATUS: VERIFIED`)

### 4.2 Mandatory Structural Sections (Closed Markdown `## ` Headings)

Outside fenced code blocks, the report declares top-level sections using column-0 `## <Heading>` lines with non-empty body text beneath each heading. The validator recognizes the exact **eleven** closed section titles below (case-sensitive, single line, no duplicate headings; unrecognized column-0 `## ` headings as well as 1–3 space indented `## ` headings and 0–3 space indented tab-separated or bare `##` lines outside fenced code blocks fail closed as `unknownHeading`):

| Required Heading | Required When | Purpose |
| :--- | :--- | :--- |
| `## Framework` | Always | Locked Phase-1 $\mathcal{F}$ ($\mathcal{L}_{\text{obs}}$, $\mathcal{L}_{\text{theo}}$, $\Gamma$, $O$, competing hypotheses, $\mathcal{H}$, $C$, $\subsetneq$, $\delta$, manifest/digest) |
| `## Execution Evidence` | Always when `EXECUTED: true` or `STATUS: VERIFIED` | Exact commands run and captured raw `stdout`/`stderr` verdicts |
| `## Code Premise Checks` | Always when `MODE: EMPIRICAL` | Machine-checked verification of code-level algebraic/constant/control-flow premises against executing source |
| `## Minimality` | Always when `STATUS: VERIFIED` or `MODE: EMPIRICAL` | Obligation 3 countermodels (`FORMAL_PROOF`) or Halpern–Pearl $do$-interventions / subtractive ablations (`EMPIRICAL`) |
| `## Local Rigidity` | Always when `STATUS: VERIFIED` | Obligation 4 $\delta$-perturbation countermodels (`FORMAL_PROOF`) or perturbation sweeps & surviving free parameters (`EMPIRICAL`) |
| `## Novel Reach` | Always when `STATUS: VERIFIED` or `MODE: EMPIRICAL` | Obligation 5 $O_{\text{novel}}$ entailment + non-entailment countermodel (`FORMAL_PROOF`) or rival-splitting held-out unseen observable verification (`EMPIRICAL`) |
| `## Trusted Computing Base` | Always | Every unproved axiom in $\Gamma$, abstraction/encoding boundary, and adversarial challenges to $\delta$ |
| `## Global Limits` | Always | Where local proofs stop (Quine–Duhem underdetermination outside $\mathcal{H}$, incompleteness, finite-sample limits) |
| `## Falsification Protocol` | Always | **(a) Executed Active Falsification Probe(s)** on `EXECUTED: true` reports (at least one isolated boundary/scope-break attempt with raw command and observed outcome) and **(b) Open External Falsifier** (exact unseen empirical or formal observation $\neg O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ that refutes $H$) |
| `## Fail-Closed Diagnosis` | Always when `STATUS: PARTIAL` or `STATUS: FAILED` | Exact undischarged obligations, preserved counterexamples/failures, and root-cause diagnosis |
| `## Iteration Log` | Always when `REPAIR_ROUNDS_USED > 0` or `STATUS != VERIFIED` | Chronological round-by-round repair trace (or justification of `EARLY_STOP` / unexecuted template) |

### 4.3 Fail-Closed Verdict Invariants

`hard-to-vary check` / `hard-to-vary audit` accepts a report if and only if:

1. The header parses cleanly under §4.1 (all 6 required keys including `MODE`, optional `EARLY_STOP` in `{PROVED_IMPOSSIBLE, EXTERNAL_BLOCKER}`, valid enums, $0 \le k \le 5$, $0 \le r \le 3$, and `EXECUTED = false → TOOLING = "none"`).
2. Every backtick code fence opens at column 0 and closes cleanly at column 0 with at least as many backticks and no trailing whitespace or characters (unclosed fences, malformed or 1–3 space indented closing fences, 1–3 space indented opening backtick fences, and 0–3 space indented tilde `~~~` fences fail closed as `unclosedCodeFence`, while 4+ space indented code blocks and shorter nested backtick fences remain permitted), every `##` heading outside fences is a column-0 `## <Title>` matching one of the 11 closed titles above (1–3 space indented `## ` headings and 0–3 space indented tab-separated or bare `##` lines fail closed as `unknownHeading`), no duplicate headings appear, and every section body contains at least one non-whitespace, non-control character (excluding C0/DEL control characters `0x00–0x1F` and `0x7F`).
3. Every required section for the declared `(STATUS, MODE, EXECUTED, REPAIR_ROUNDS_USED)` is present: `## Framework`, `## Trusted Computing Base`, `## Global Limits`, `## Falsification Protocol` always; `## Execution Evidence` whenever `EXECUTED = true` or `STATUS = VERIFIED`; `## Code Premise Checks`, `## Minimality`, and `## Novel Reach` whenever `MODE = EMPIRICAL`; `## Minimality`, `## Local Rigidity`, and `## Novel Reach` whenever `STATUS = VERIFIED`; `## Fail-Closed Diagnosis` whenever `STATUS = PARTIAL` or `STATUS = FAILED`; and `## Iteration Log` whenever `REPAIR_ROUNDS_USED > 0` or `STATUS != VERIFIED`. (`FORMAL_PROOF` `PARTIAL`/`FAILED` reports leave `## Minimality`, `## Local Rigidity`, and `## Novel Reach` optional so fail-closed diagnoses need not fabricate undischarged obligations.)
4. If `STATUS = VERIFIED`, then `EXECUTED = true`, `TOOLING` is not a case variant of `"none"`, `OBLIGATIONS_DISCHARGED = 5/5`, and `EARLY_STOP` MUST be omitted (`earlyStopOnVerified`).
5. If `STATUS = PARTIAL` or `STATUS = FAILED`, then `OBLIGATIONS_DISCHARGED < 5/5`.
6. If `EXECUTED = false`, then `STATUS` MUST NOT be `VERIFIED` and `TOOLING` MUST equal `"none"`.
7. If `MODE = FORMAL_PROOF`, `EXECUTED = true`, and `STATUS != VERIFIED`, then either `REPAIR_ROUNDS_USED = 3/3` or `EARLY_STOP` is declared (`prematureFormalProofExit`).

### 4.4 CLI Commands, Launcher & Privacy-Safe History Telemetry

`scripts/hard-to-vary.sh` first reads and validates the SemVer `<version>` from `plugin.json` fail-closed before probing any candidate binary. It accepts a candidate binary only when `"$bin" --version` (probed with `stdin` redirected from `/dev/null` and a self-invocation recursion guard) exits `0` with single-line `stdout` matching `hard-to-vary <version> (*`. In order, it checks a non-symlink local build (`.lake/build/bin/hard-to-vary`), `hard-to-vary` on `PATH` (`command -v hard-to-vary`), and the versioned cache `${XDG_CACHE_HOME:-$HOME/.cache}/hard-to-vary/v<version>/hard-to-vary`, emitting a concise `stderr` notice and falling through to the next stage whenever an existing candidate fails the version check. If no existing candidate matches, it downloads the prebuilt release binary (`darwin-arm64` or `linux-x86_64`) for the `plugin.json` version over HTTPS, verifies its SHA-256 digest fail-closed against bundled `scripts/release-checksums.txt` when present or the versioned release `SHA256SUMS.txt` otherwise (plus fail-closed SLSA provenance via `gh attestation verify` pinned to signer workflow `rbeauchamp/hard-to-vary/.github/workflows/release.yml`, release tag `--source-ref refs/tags/v<version>`, and GitHub-hosted runners via `--deny-self-hosted-runners` when `gh` is authenticated to `github.com`), verifies the extracted binary's `--version` output fail-closed before caching it safely (refusing symlinks and non-regular targets), or falls back to `lake build --wfail hard-to-vary` in a source checkout when Lean 4 (`leanprover/lean4:v4.37.1`) is installed (verifying the rebuilt binary's `--version` fail-closed; automatic `lake build` remains disabled inside installed plugin directories unless `HARD_TO_VARY_ALLOW_PLUGIN_BUILD=1` is set).

```sh
# Print a ready-to-fill valid report skeleton
scripts/hard-to-vary.sh init --mode formal-proof > report.md
scripts/hard-to-vary.sh init --mode empirical > report.md

# Audit a report fail-closed (also accepts '-' for stdin, --json, --no-record, --history <path>, --project <name>)
scripts/hard-to-vary.sh check examples/formal-proof/report.md
scripts/hard-to-vary.sh check examples/empirical/report.md --json

# View privacy-safe local verification statistics (zero report prose, paths, or secrets stored)
scripts/hard-to-vary.sh stats
scripts/hard-to-vary.sh stats --json
```

Command contract:

- `hard-to-vary check <file|-> [--json] [--no-record] [--history <path>] [--project <name>]` (alias `audit`): Audits a report fail-closed (exit `0` on valid, exit `1` on invalid). Unless `--no-record` is passed, appends one privacy-safe JSONL summary line to `${XDG_DATA_HOME:-$HOME/.local/share}/hard-to-vary/history.jsonl` (overridable via `--history <path>`) recording ONLY `ts_unix`, sanitized `project` (from `--project <name>` when provided, bypassing Git probing; when omitted, resolved through the proved pure core `HardToVary.Project.deriveDefaultProjectName` from `git rev-parse --path-format=absolute --git-common-dir` with `GIT_OPTIONAL_LOCKS=0` and `GIT_TERMINAL_PROMPT=0`—selecting the parent checkout directory basename when the common directory ends with `/.git`, or querying `git config --get remote.origin.url` when it does not (such as bare repositories or submodules) and extracting the trailing repository segment from HTTPS, SSH/SCP, `file://`, or local-path remotes stripped of trailing slashes, query/fragment suffixes, and trailing `.git` without ever emitting hostnames, owners, or embedded credentials—and falling back cleanly to `sanitizeProjectName (cwdBase?.getD "unknown")` outside Git, when `git` is unavailable, or when Git metadata yields no valid name; all outputs satisfy the `[A-Za-z0-9._-]` allowlist, max 128 chars, mapping empty/`.`/`..` to `"unknown"`), closed enums (`mode`, `status`, `early_stop`, `verdict`, `error_code`), boolean `executed`, and counts (`obligations_discharged`, `repair_rounds_used`)—never report prose, file paths, tooling free text, or secrets. Missing, blank, control-character-only, flag-like (`-*`), or duplicate `--project` / `--history` invocations are rejected fail-closed, and single-line text-mode `stderr` diagnostics are sanitized to printable ASCII (`sanitizeTerminalText`).
- `hard-to-vary init --mode <formal-proof|empirical>`: Prints a ready-to-fill valid report skeleton to `stdout` that passes `hard-to-vary check --no-record -` immediately (`STATUS: PARTIAL`, `EXECUTED: false`, `0/5`).
- `hard-to-vary stats [--history <path>] [--json]`: Strictly parses JSONL history under RFC 8259 object/string/number rules (rejecting trailing commas, duplicate or unknown keys, leading zeros, unescaped `< 0x20` control characters, and lone/invalid UTF-16 surrogates while decoding valid surrogate pairs), enforces valid `project` names, bounded counts (`obligations_discharged <= 5`, `repair_rounds_used <= 3`), the closed `error_code` allowlist, and `verdict`/`error_code` consistency, and summarizes recorded history (total checks, `ok`/`error`, counts by `mode` and `status`, mean `repair_rounds_used`, `early_stop` counts, and top `error_code` frequencies with printable-ASCII terminal sanitization in text mode and diagnostics); missing, blank, control-character-only, flag-like (`-*`), or duplicate `--history` invocations are rejected fail-closed.
- `hard-to-vary --version` / `hard-to-vary --help`: Displays binary/Lean version or usage.

---

## 5. Lean-First Verification Stack & Library Usage

Every Lean 4 artifact in `rbeauchamp/hard-to-vary` adheres to a strict formal engineering baseline (`test_policy: forbid`—zero unit tests substituted for proofs):

- **Kernel-Checked Core (`HardToVaryCore` / `HardToVary`):** Pure Lean `v4.37.1` definitions and theorems with zero Mathlib or specification dependencies, linted under [`rbeauchamp/regula`](https://github.com/rbeauchamp/regula) (`standard-logical`: zero `sorry`, custom axioms, panics, `partial`, or `unsafe`). Lean 4 projects can depend directly on `HardToVary` in `lakefile.toml` to import `ExplanatoryFramework` (including `RefutedBy` and `SeparatesRivals`), `HardToVaryExplanation`, `CodePremiseCert`, and structural, refutation, and rival-separation theorems.
- **Intent-First Isolated Specifications (`specification/`):** Standalone Lake sub-package using [`rbeauchamp/lean-intent`](https://github.com/rbeauchamp/lean-intent) (`v0.9.0` opt-in confirmation mode: `O1–O5`, `OPair`, interim degenerate/attack proofs for composite types, independent bidirectional blind second-model comparisons, `Cone`, `Implementation`, package-scoped `Required`, `Execution.Read.checkStrict`, and axiom auditing via `lake exe spec-check`, with human confirmations recorded in [specification/confirmation.md](specification/confirmation.md) and Git history rather than an in-Lean `OwnersLog`—see [specification/README.md](specification/README.md)) so the shipped `hard-to-vary` binary carries zero specification dependency weight.
- **Zero Lean Comments (`rbeauchamp/lean-no-comments`):** Enforces `0` comments across all four Lean comment forms (`--`, `/- -/`, `/-- -/`, `/-! -/`) in both root and `specification/` workspaces.
- **Zero Python in the Shipped Package:** Core library, CLI, history/stats engine, and plugin installer use Lean 4 and POSIX `sh` exclusively.

---

## 6. Trusted Computing Base, Boundaries & Harness Support

`hard-to-vary` separates machine-checked guarantees from assumed boundaries explicitly:

- **Proved (`HardToVaryCore` + `specification/`):** Structural properties of the five explanation obligations plus direct refutation and rival-separation theorems (`HardToVary.Obligations`: `RefutedBy`, `SeparatesRivals`, `not_entails_of_refutedBy`, `not_adequate_of_refutedBy_target`, `rivals_separated_not_both_entail`), closed-subset YAML header parsing (`parseHeader`), closed Markdown section extraction (`parseSections`), fail-closed `FORMAL_PROOF` / `EMPIRICAL` + anti-quitting report validation invariants (`validateReport`), and pure default-project derivation and sanitization invariants (`HardToVary.Project`: `extractRepoFromGitCommonDir`, `extractRepoFromRemoteUrl`, `deriveDefaultProjectName`, `deriveDefaultProjectName_valid`, `deriveDefaultProjectName_safe`, `deriveDefaultProjectName_idempotent`, `gitCommonDirEndsWithDotGit_wrap_ws`, `extractRepoFromGitCommonDir_wrap_ws`, `extractRepoFromRemoteUrl_wrap_ws`, `extractRepoFromGitCommonDir_nonBare`, `extractRepoFromGitCommonDir_nonBare_with_trailing`, `extractRepoFromGitCommonDir_of_not_endsWithDotGit`, `extractRepoFromGitCommonDir_nonDotGit_segment`, `extractRepoFromGitCommonDir_bare`, `extractRepoFromRemoteUrl_network_scheme`, `extractRepoFromRemoteUrl_scheme_noPath`, `extractRepoFromRemoteUrl_scheme_emptyPath`, `extractRepoFromRemoteUrl_network_dotGit_noOwnerLeak`, `extractRepoFromRemoteUrl_scp`, `extractRepoFromRemoteUrl_scp_dotGit_noOwnerLeak`, `extractRepoFromRemoteUrl_scp_emptyPath`, `extractRepoFromRemoteUrl_credentials_noColon`, `extractRepoFromRemoteUrl_file_url`, `extractRepoFromRemoteUrl_file_dotGit`, `extractRepoFromRemoteUrl_local_abs_path`, `deriveDefaultProjectName_of_extractRepoFromGitCommonDir`, `deriveDefaultProjectName_nonBare`, `deriveDefaultProjectName_nonBare_with_trailing`, `deriveDefaultProjectName_of_not_endsWithDotGit_with_remote`, `deriveDefaultProjectName_bare_with_remote`, `deriveDefaultProjectName_wrap_ws_commonDir`, `deriveDefaultProjectName_wrap_ws_remoteUrl`, and non-Git/missing-metadata fallback theorems).
- **Proved (`HardToVaryCLI`):** Template validity of `formalProofTemplate` and `empiricalTemplate` under `HardToVary.Validate.auditReport` (`formalProofTemplate_valid`, `empiricalTemplate_valid`, `empiricalTemplate_includes_localRigidity`), CLI argument parser invariants (`parseArgs_check_eq_audit`, `parseArgs_audit_project_sanitized`, `parseAuditArgs_project_none_when_omitted`, and fail-closed missing/blank/control-only/flag-like/duplicate rejection for `--project` and `--history`), strict JSONL history parser soundness and round-trip invariants (`parseEntryLine_sound`, `parseJsonFieldsAux_rejects_trailing_comma`, `parseJsonObject_keys_nodup`, `checkAllowedHistoryKeys_sound`, `parseEntryLine_formatEntryJson`, `parseEntryLine_entryFromOk`, `parseEntryLine_entryFromOk_of_auditReport`, `parseEntryLine_entryFromError`, `parseEntryLine_entryFromError_of_parseHeader`, `parseHistoryContent_formatHistoryLines`), printable-ASCII terminal sanitization (`sanitizeTerminalText_printable`, `sanitizeTerminalText_of_printable`, `formatStderrDiagnostic_printable`, `formatStderrDiagnostic_noLineBreak`, `formatStderrDiagnostic_of_printable`), `summarizeHistory` count-conservation invariants, and standard-axiom hygiene across all `.defnInfo` and `.thmInfo` declarations of `HardToVary.{History,CLI,Main}` audited by `lake exe spec-check` (see [specification/README.md](specification/README.md#verification-gate)).
- **Trusted Computing Base (Assumed / Open Proof Obligations):** Lean `v4.37.1` kernel and standard axioms (`propext`, `Classical.choice`, `Quot.sound`), the thin `HardToVaryCLI` I/O, Git-metadata probing (`runGitQuery`, `currentProjectName`), argument-dispatch, and JSON/text output-formatting shell (`HardToVary.{History,CLI,Main}`), the POSIX `sh` release launcher (`scripts/hard-to-vary.sh`), Antigravity's plugin loader, and the prose content inside report sections—static `hard-to-vary check` enforces only presence, uniqueness, and non-emptiness of `## Falsification Protocol` (never parsing prose sub-items `(a)`/`(b)` or checking whether an executed active falsification probe appears on `EXECUTED: true` reports), leaving sub-item presence, probe completeness, and the factual integrity of pasted execution and falsification outputs outside the static section validator.
- **Harness Support:** First-class plugin packaging ships for Antigravity (`agy`). This specification, the Lean 4 library, and the compiled `hard-to-vary` CLI are harness-agnostic; community pull requests adding adapters for other coding-agent harnesses or worked examples are welcome under [CONTRIBUTING.md](CONTRIBUTING.md).
