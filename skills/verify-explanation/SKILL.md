---
name: verify-explanation
description: >-
  Synthesize and audit a hard-to-vary explanation (H) for a mission-critical failure, security flaw, or costly design claim (O) across five obligations (Consistency, Adequacy, Minimality, Local Rigidity, Non-Trivial Reach) with explicit FORMAL_PROOF (Verification) vs. EMPIRICAL (Validation) routing, competing-hypothesis separation, bounded 3-round repair, and a fail-closed TCB/falsification gate. Load ONLY for mission-critical production/system autopsies, trust-boundary/soundness/security root-cause analyses, costly architecture/pre-formalization claims, or explicit /verify-explanation invocations. Do NOT load for routine code edits, trivial bugs, or ordinary PRs.
user-invocable: true
---

# verify-explanation

Synthesize a candidate explanation ($H$) for a target **explanandum** ($O$), audit its five **hard-to-vary** obligations using the mathematical instruments valid for the domain, and fail closed with an explicit Trusted Computing Base (TCB) and falsification protocol. Normative definitions, report grammar, and CLI specifications live in [SPEC.md](../../SPEC.md).

## Step 0: Mission-Critical Gate & Mode Selection

Confirm the task meets the mission-critical bar (production incident or complex system autopsy, trust-boundary/soundness/security RCA, costly architecture or pre-formalization discovery claim, or explicit `/verify-explanation`). If not, do not run this protocol.

Extract context already in the conversation or workspace without asking the user to re-type it:
- **Explanandum ($O$):** exact observations, logs, formal traces, failure symptoms, or tolerances.
- **Background Context ($\Gamma$):** axioms, executing source code/commits, domain laws, or environment bounds.
- **Observational vs. Theoretical Vocabulary ($\mathcal{L}_{\text{obs}}$ vs. $\mathcal{L}_{\text{theo}}$).**

Select the domain-matched mode (never fake `FORMAL_PROOF` via a toy surrogate on an empirical system):
- **`FORMAL_PROOF` (Verification):** Discrete, logical, parser, protocol, security, or specification systems where Lean 4 (`import HardToVary`), Z3, or TLA+ directly encodes the real semantics.
- **`EMPIRICAL` (Validation):** Production services, distributed workloads, simulations, scientific experiments, noisy traces, or adaptive/learning agents where end-to-end solver deduction over the full system is invalid.

## Phase 1: Lock Baseline Facts & Competing Hypotheses

Before running experiments or proofs, lock the explanatory framework $\mathcal{F}$ (recording a content SHA-256 digest when written to disk) per `SPEC.md` §2–§3:
1. Lock $\Gamma$, $O$, complexity metric $C(H)$, component removal ($\subsetneq$), and non-trivial perturbations ($\delta$). For `FORMAL_PROOF` defect, soundness, and specification audits, include **representation and order perturbations** in $\delta$ (for example, valid reordered lists tested against order-sensitive sublist predicates).
2. **Competing Rivals (Mandatory for `EMPIRICAL` and `FORMAL_PROOF` Defect/Soundness/Spec Audits):**
   - **In `EMPIRICAL` mode:** State at least **two competing candidate hypotheses** ($H_1, H_2, \dots$) that could plausibly account for $O$ before inspecting held-out data or running ablations, so subsequent tests genuinely separate rivals rather than confirming a single narrative.
   - **In `FORMAL_PROOF` defect, soundness, and specification audits:** Explicitly state and attempt to prove the **Steelman / Existing-Sufficiency Rival ($H_0$)** (*"existing artifacts already compose to establish the intended claim on its proper domain"*) before claiming a defect or narrowing signatures in place, and verify every proposed prose or code resolution option against primary type and invariant definitions.

**Immutability Rule:** Once locked, NEVER weaken $\Gamma$, drop observations from $O$, or trivialize $\delta$ to force a pass.

## Phase 2: Check Code & Math Premises Directly Against Source First

Before testing macro-level mechanisms, mechanically verify every local algebraic, constant, type, concurrency, or control-flow premise of your candidate hypotheses directly against the real executing source code or specification (Lean 4 lemmas, AST/static checks, or exact arithmetic — zero unverified hand math). Eliminate any hypothesis whose code premises are false.

## Phase 3: Discharge Obligations Using Domain-Matched Instruments

Execute real local checkers (`lean`, `z3`, `cvc5`, or domain diagnostics for `EMPIRICAL` investigations) and capture raw commands and outputs:

- **In `FORMAL_PROOF` mode** (Formal Verification & AXp/CXp duality): Discharge all 5 obligations mechanically over exact semantics — witness model for $\Gamma \cup \{H\}$ (**Consistency**), kernel proof or `unsat` for $\Gamma \cup \{H\} \vdash O$ (**Adequacy**), countermodels for every strict sub-theory $H' \subsetneq H$ (**Minimality**), countermodels under non-trivial $\delta$-perturbations including representation/order perturbations (**Local Rigidity**), and a novel consequence $O_{\text{novel}}$ entailed by $\Gamma \cup \{H\}$ but not $\Gamma \cup \{O\}$ (**Non-Trivial Reach**). On defect, soundness, and specification audits, test and separate $H$ from the Phase 1 Steelman / Existing-Sufficiency Rival ($H_0$) (`ExplanatoryFramework.SeparatesRivals` / `RefutedBy` in `HardToVary.Obligations`), and verify proposed prose or code resolution options against primary type and invariant definitions.
- **In `EMPIRICAL` mode** (Halpern–Pearl SCMs, MDL/Identifiability & Rival-Splitting Testing):
  - **Code Premise Checks & Adequacy:** Ground the causal mechanism in Phase 2 checked premises while separating checked facts from dynamical projections in the TCB.
  - **Minimality:** Run controlled single-defect Halpern–Pearl $do$-interventions or equal-budget subtractive ablations verifying each retained component carries load and rules out memorization ($C(H) + C(O \mid H)$).
  - **Local Rigidity:** Run pre-registered perturbation sweeps (parameter/load/scale ladders, precision parity, boundary checks) and flag any unidentifiable free parameter that survives perturbation.
  - **Non-Trivial Reach ($O_{\text{novel}}$ — Mandatory):** Lock at least one sharp, quantitative prediction that **splits $H$ from the Phase 1 competing rivals**, and check it against uninspected held-out telemetry (zero retuning) or unseen environments.

### Active Pre-Verdict Falsification Probes (Mandatory Before Final Verdict)

Before finalizing any `EXECUTED: true` report (in either `FORMAL_PROOF` or `EMPIRICAL` mode), run at least one deliberate **active falsification probe** in an isolated disposable copy outside tracked trees (or directly against the executing checker boundary) trying to *break* $H$'s claimed enforcement scope or boundary—for example, injecting an unused axiom into an imported helper, adding an unpinned file, or passing a boundary-bypass input:

- Record both **(a) Executed Active Falsification Probe(s)** (raw command, exit code, and observed outcome) and **(b) Open External Falsifier** ($\neg O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$) inside `## Falsification Protocol` (preserving the closed eleven-section report grammar).
- If a probe falsifies $H$ (`RefutedBy`), **do not** emit `STATUS: VERIFIED` for the overclaim: narrow or revise $H$ within the bounded repair loop below without weakening locked $\Gamma$, $O$, or $\delta$, re-run checks and active falsification probes, and log the revision in `## Iteration Log`.

### Mandatory Bounded Repair Loop (Max 3 Rounds)

On any failing required check or falsifying active probe, you **MUST** iterate up to **3** bounded repair rounds (fixing proof tactics, syntax, or refining $H$) before emitting `PARTIAL` or `FAILED`. NEVER weaken $\Gamma$, drop observations from $O$, or neuter $\delta$.

- **In `FORMAL_PROOF` mode:** An executed non-`VERIFIED` report is rejected fail-closed (`prematureFormalProofExit`) unless you either exhausted all `3/3` repair rounds or declared an explicit `EARLY_STOP: PROVED_IMPOSSIBLE` or `EARLY_STOP: EXTERNAL_BLOCKER` (never declare `EARLY_STOP` on `VERIFIED` reports).
- **In `EMPIRICAL` mode:** Once all mandatory empirical checks (`## Code Premise Checks`, `## Minimality`, `## Novel Reach`, plus Phase 4) pass and $H$ survives the mandatory executed active pre-verdict falsification probe(s) (for `EXECUTED: true` reports), finish cleanly without fake extra loops; if any mandatory empirical check fails or an active falsification probe falsifies $H$, likewise iterate up to `3` bounded repair rounds before halting.
- Whenever `REPAIR_ROUNDS_USED > 0` or `STATUS != VERIFIED`, log every round's revision and verdict in `## Iteration Log`. If any obligation remains undischarged after Round 3 (or upon a valid `EARLY_STOP`), trigger the Fail-Closed Rule immediately.

## Phase 4: Emit Report & Run Fail-Closed Validator

Generate a valid starter skeleton with `scripts/hard-to-vary.sh init --mode formal-proof` or `scripts/hard-to-vary.sh init --mode empirical`.

Start the report on line 1 with the closed YAML header from `SPEC.md` §4.1 (no comment or blank lines inside the YAML block; omit `EARLY_STOP` on `VERIFIED` reports):

```yaml
STATUS: VERIFIED | PARTIAL | FAILED
MODE: FORMAL_PROOF | EMPIRICAL
EXECUTED: true | false
TOOLING: <exact tools and versions | none>
OBLIGATIONS_DISCHARGED: <0-5>/5
REPAIR_ROUNDS_USED: <0-3>/3
```

On non-`VERIFIED` reports only, you may add `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER` inside the YAML block. Include every required `## ` section for `(STATUS, MODE, EXECUTED, REPAIR_ROUNDS_USED)` from the closed eleven-section grammar in `SPEC.md` §4.2 (non-empty bodies, no duplicates, no unrecognized `## ` headings outside fenced code blocks), recording both **(a) Executed Active Falsification Probe(s)** and **(b) Open External Falsifier** inside `## Falsification Protocol` on executed reports.

Validate the report fail-closed before finalizing:

```sh
scripts/hard-to-vary.sh check <report.md>
```

Use `--json` for structured output, `--no-record` to skip local privacy-safe JSONL history logging, `--history <path>` to override the history file, `--project <repo>` to attribute telemetry to the target repository when invoking `check` from a multi-repo coordination root (defaulting to the enclosing Git repository name, or the current directory basename outside Git, when omitted), or `scripts/hard-to-vary.sh stats [--json]` to inspect history trends. If `hard-to-vary check` rejects the report or any obligation stays undischarged after Round 3, emit `STATUS: PARTIAL` or `FAILED`, preserve the exact failing goal or counterexample verbatim, and halt claims of full verification.
