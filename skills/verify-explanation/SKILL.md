---
name: verify-explanation
description: >-
  Synthesize and mechanically verify a hard-to-vary explanation (explanans H) for a mission-critical explanandum (O) across five obligations (Consistency, Adequacy, Minimality, Local Rigidity, Non-Trivial Reach) with explicit Mode A (Formal Proof — Verification) vs. Mode B (Empirical — Validation) routing and a fail-closed TCB/falsification gate. Load ONLY for mission-critical post-diagnostic scientific analyses, pre-formalization discovery clearance claims, trust-boundary/soundness/security root-cause analyses, or explicit /verify-explanation invocations. Do NOT load for routine code edits, trivial bugs, or ordinary PRs.
user-invocable: true
---

# verify-explanation

Synthesize a candidate explanation ($H$, the *explanans*) for a target **explanandum** ($O$), mechanically discharge its five **hard-to-vary** obligations to the greatest extent mathematically valid for the domain, and fail closed with an explicit Trusted Computing Base (TCB) and falsification protocol.

## Step 0: Mission-Critical Gate & Mode Selection

First verify that this task genuinely meets the mission-critical bar (post-diagnostic scientific autopsy, pre-formalization discovery/clearance package, trust-boundary/soundness/security RCA, or explicit user request). If not, do not run this heavy protocol.

Extract context already present in the conversation or workspace (never ask the user to re-type it):
- **Explanandum ($O$):** exact observations, formal traces, failure modes, or measurement tolerances.
- **Background Context ($\Gamma$):** axioms, code semantics, domain laws, or prior assumptions.
- **Observational vs. Theoretical Vocabulary ($\mathcal{L}_{\text{obs}}$ vs. $\mathcal{L}_{\text{theo}}$).**

Then choose the **domain-matched mode** (never fake Mode A on a stochastic system via a toy surrogate):

- **Mode A (`FORMAL_PROOF` — Verification, "Did we build it right?"):** Discrete, logical, static-analysis, security, or formal-specification systems where Lean 4, Z3, or TLA+ directly encodes the real semantics. Prefer Lean 4 (`import HardToVary`) when working in a Lean repository; otherwise auto-select the strongest executable solver available locally.
- **Mode B (`EMPIRICAL` — Validation, "Did we build the right thing / how does reality behave?"):** Stochastic, empirical, or long-horizon dynamical systems (such as continual-learning agents, large simulations, or physical traces). Explicitly forbid surrogate-model `VERIFIED 5/5` theater: machine-check code-level premises directly against real source, check Minimality via Halpern–Pearl $do$-interventions or subtractive double ablations, probe Local Rigidity via pre-registered perturbation sweeps, and verify Non-Trivial Reach ($O_{\text{novel}}$) on uninspected held-out observables.

## Phase 1: Lock the Explanatory Framework ($\mathcal{F}$)

Before proposing $H$, define and **lock** $\mathcal{F}$ (recording a content SHA-256 digest when written to disk):
1. Split $\mathcal{L}_{\text{obs}}$ and $\mathcal{L}_{\text{theo}}$.
2. Formalize $\Gamma$ (axioms, source files/commits, domain laws, tolerances).
3. Encode $O \in \mathcal{L}_{\text{obs}}$.
4. Fix hypothesis grammar $\mathcal{H}$ and syntactic complexity metric $C(H)$.
5. Fix strict component removal ($\subsetneq$) and non-trivial local perturbation ($\delta$, excluding trivial gauge symmetries).

**Immutability Rule:** Once locked, NEVER weaken $\Gamma$, drop observations from $O$, or trivialize $\delta$ to force $H$ to pass.

## Phase 2: Construct $H$ Under One Primary Formalism

Select the single primary formalism best suited to $O$:
- **Formal / Abductive XAI (AXp / CXp Duality):** Subset-minimal Abductive Explanation + dual Contrastive Explanations.
- **Structural Causal Models (Halpern–Pearl):** $(\mathcal{U}, \mathcal{V}, \mathcal{F})$ with counterfactual sufficiency and minimality under $do$-interventions.
- **Two-Part Compression (MDL):** Evaluate $C(H) + C(O \mid H)$ under the locked metric to rule out lookup-table memorization ($H := O$).

## Phase 3: Discharge & Execute the Five Proof Obligations

Execute real local checkers (`lean`, `z3`, `cvc5`, C/Rust/Python scripts for Mode B domain checks) and capture raw `stdout`/`stderr`:

1. **Consistency (Witness Model):** $\exists \mathcal{M},\ \mathcal{M} \models \Gamma \cup \{H\}$ (or machine-checked code-premise consistency in Mode B).
2. **Adequacy (Entailment):** $\Gamma \cup \{H\} \vdash O$ (or code-grounded causal derivation in Mode B, separating proved code facts from dynamical projections).
3. **Minimality (Zero Dead Weight):** $\forall H' \subsetneq H,\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (Mode A countermodels; Mode B single-defect $do$-interventions or equal-budget subtractive ablations).
4. **Local Rigidity (Hard to Vary):** $\forall H' \in \delta(H),\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (Mode A countermodels; Mode B pre-registered perturbation sweeps & boundary-tightness checks flagging any surviving free parameter).
5. **Non-Trivial Reach (Novelty):** $\exists O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ entailed by $\Gamma \cup \{H\}$ and **not** entailed by $\Gamma \cup \{O\}$ without increasing $C(H)$ (Mode A countermodel for $\Gamma \cup \{O, \neg O_{\text{novel}}\}$; Mode B mandatory check of $O_{\text{novel}}$ on held-out uninspected observables or unseen out-of-family streams).

### Mandatory Bounded Repair Loop (Max 3 Rounds)

On any failing required check, you **MUST** iterate up to **3** bounded repair rounds (fixing proof tactics, syntax, or refining $H$) before emitting `PARTIAL` or `FAILED`. NEVER weaken $\Gamma$, drop observations from $O$, or neuter $\delta$.

- **In `FORMAL_PROOF` mode:** An executed non-`VERIFIED` report is rejected fail-closed (`prematureFormalProofExit`) unless you either exhausted all `3/3` repair rounds or declared an explicit `EARLY_STOP: PROVED_IMPOSSIBLE` or `EARLY_STOP: EXTERNAL_BLOCKER` (never declare `EARLY_STOP` on `VERIFIED` reports).
- **In `EMPIRICAL` mode:** Once all mandatory empirical checks (`## Code Premise Checks`, `## Minimality`, `## Novel Reach`, plus Phase 4) pass, finish cleanly without fake extra loops; if any mandatory empirical check fails, likewise iterate up to `3` bounded repair rounds before giving up.
- Whenever `REPAIR_ROUNDS_USED > 0` or `STATUS != VERIFIED`, record every round's change and verdict in `## Iteration Log`. If any obligation remains undischarged after Round 3 (or upon a valid `EARLY_STOP`), trigger the Fail-Closed Rule immediately.

## Phase 4: Epistemic Boundary, Validator Check & Fail-Closed Gate

You can generate a valid starter skeleton with `scripts/hard-to-vary.sh init --mode formal-proof` or `scripts/hard-to-vary.sh init --mode empirical`.

Emit the report starting on line 1 with the exact YAML status header from `SPEC.md` (omit `EARLY_STOP` on normal `VERIFIED` reports):

```yaml
STATUS: VERIFIED | PARTIAL | FAILED
MODE: FORMAL_PROOF | EMPIRICAL
EXECUTED: true | false
TOOLING: <exact tools and versions | none>
OBLIGATIONS_DISCHARGED: <0-5>/5
REPAIR_ROUNDS_USED: <0-3>/3
# Optional on non-VERIFIED reports only:
# EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER
```

Include every mandatory `## ` section (`## Framework`, `## Execution Evidence`, `## Code Premise Checks` [Mode B `EMPIRICAL`], `## Minimality`, `## Local Rigidity`, `## Novel Reach`, `## Trusted Computing Base`, `## Global Limits`, `## Falsification Protocol`, `## Iteration Log` whenever `REPAIR_ROUNDS_USED > 0` or `STATUS != VERIFIED`, and `## Fail-Closed Diagnosis` when `PARTIAL`/`FAILED`).

Validate the finished report fail-closed with the compiled Lean 4 validator before finalizing:

```sh
scripts/hard-to-vary.sh check <report.md>
```

(Pass `--json` for machine-readable output, `--no-record` to skip appending to the privacy-safe local JSONL history log, `--history <path>` to override the history file, or run `scripts/hard-to-vary.sh stats [--json]` to inspect check history.)

If `hard-to-vary check` (or its alias `hard-to-vary audit`) rejects the report or any obligation remains undischarged after Round 3, set `STATUS: PARTIAL` or `FAILED`, preserve the exact failing goal or counterexample, and halt claims of full verification.
