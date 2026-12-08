# Hard-to-Vary Formal Explanation Specification (`v0.1.0`)

## Plain-English Overview

A fluent story is cheap. Anyone inspecting a failed experiment, a broken continual-learning agent, or a subtle software bug can point at half a dozen suspicious lines and weave a plausible narrative that fits what already happened. David Deutsch's insight in *The Beginning of Infinity* cuts cleanly through stories: **a good explanation is hard to vary**. Every component carries real weight; changing any essential part breaks the account; and the explanation reaches beyond the facts used to build it, making sharp new predictions that reality can refute.

Good explanations matter because they:

1. **Have reach beyond the original problem** — predicting unseen observables and holding outside the exact case that prompted them.
2. **Enable reliable error correction** — isolating exactly which premise or mechanism failed so fixes close whole defect classes instead of patching symptoms.
3. **Make technology and wealth possible** — turning fragile guesswork into dependable invariants that builders can compose safely.
4. **Protect against dogma and authority** — letting compilers, formal solvers, and held-out observations decide what stands, rather than prestige or rhetoric.

This specification translates that philosophy into a concrete, Lean-first, fail-closed verification contract for **mission-critical explanations** across any domain.

---

## 1. Mission-Critical Scope Gate

This protocol is intentionally **not** a default gate for routine edits, typo fixes, or ordinary pull requests. Apply it when an explanation governs a high-cost, multi-week, scientific, or trust-boundary decision:

1. **Post-diagnostic scientific autopsies** explaining why an agent, model, or complex system failed before redesigning it.
2. **Pre-formalization discovery or clearance claims** explaining *why* a candidate mechanism works and proving no component is dead weight before investing formalization effort.
3. **Trust-boundary, soundness, or security root-cause analyses** proving why a verifier bypass, proof hole, or security defect happened and why the fix closes the defect class.
4. **Explicit user request** (`/verify-explanation`).

---

## 2. Two-Mode Routing (Preventing the Surrogate-Model Mirage)

Different systems demand different verification architectures. Trying to force an SMT solver to deductively prove a 500,000-step stochastic average from 8,500 lines of code creates a dangerous failure mode—the **Surrogate-Model Mirage**—where an agent invents a simplified toy cartoon, mechanically proves `5/5` inside the cartoon, and hides the entire gap between cartoon and reality inside the Trusted Computing Base.

`hard-to-vary` therefore enforces an explicit two-mode split:

### Mode A: `DEDUCTIVE` (Discrete, Logical, Static, and Formal Systems)
Use when the real semantics of the target system can be encoded directly in Lean 4, Z3, TLA+, or another formal solver without simplifying away the behavior under study.

All **five obligations** are discharged mechanically over a locked explanatory framework $\mathcal{F} = (\mathcal{L}_{\text{obs}}, \mathcal{L}_{\text{theo}}, \Gamma, O, \mathcal{H}, C, \subsetneq, \delta)$:

1. **Consistency (Witness Model):** $\exists \mathcal{M},\ \mathcal{M} \models \Gamma \cup \{H\}$ (rules out vacuous truth by explosion).
2. **Adequacy (Entailment):** $\Gamma \cup \{H\} \vdash O$ (kernel-checked proof or `unsat` refutation of $\Gamma \cup \{H, \neg O\}$).
3. **Minimality (Zero Dead Weight):** $\forall H' \subsetneq H,\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (countermodels showing no strictly smaller sub-theory entails $O$).
4. **Local Rigidity (Hard to Vary):** $\forall H' \in \delta(H),\ \exists \mathcal{M}_{H'},\ \mathcal{M}_{H'} \models \Gamma \cup \{H', \neg O\}$ (non-trivial perturbations excluding gauge symmetries break entailment; any surviving free parameter is explicitly flagged).
5. **Non-Trivial Reach (Novelty):** $\exists O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ such that $\Gamma \cup \{H\} \vdash O_{\text{novel}}$, $\Gamma \cup \{O\} \not\vdash O_{\text{novel}}$ (proved via countermodel $\mathcal{M} \models \Gamma \cup \{O, \neg O_{\text{novel}}\}$), and $O_{\text{novel}}$ is non-tautological without increasing $C(H)$.

### Mode B: `HYBRID_PATHOLOGY` (Stochastic, Empirical, and Long-Horizon Dynamical Systems)
Use for continual-learning agents, large simulations, physical experiments, or noisy traces where macro-level behavior cannot be derived end-to-end by an SMT solver from the full codebase.

Surrogate-model `VERIFIED 5/5` shortcuts are **explicitly forbidden**. Instead, each obligation is discharged honestly at the layer where real evidence exists:

1. **Consistency & Code-Level Premises (Machine-Checked):** Every local algebraic, constant, type, or control-flow premise in $H$ is mechanically checked directly against the real executing source code (Lean 4 lemmas or exact IEEE-754/AST decoding—zero unverified hand arithmetic).
2. **Adequacy (Code-Grounded Mechanism):** Connects the machine-checked premises to the observed explanandum $O$ while explicitly separating proved code facts from dynamical projections in the Trusted Computing Base.
3. **Minimality (Halpern–Pearl Counterfactuals / Subtractive Ablations):** Discharged via single-defect counterfactual $do$-interventions (in a clean off-repo mirror) or equal-budget subtractive double ablations showing each retained component carries weight and removing dead weight does not tie or beat $H$.
4. **Local Rigidity (Perturbation Sweeps & Tight Boundaries):** Discharged via pre-registered perturbation grids (hyperparameter width, scale ladders, numeric precision shadow parity, and boundary-tightness checks) flagging every free parameter that survives perturbation.
5. **Non-Trivial Reach ($O_{\text{novel}}$ on Uninspected Observables — Mandatory):** States at least one sharp, quantitative prediction $O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ *not* used to construct $H$ and checks it against held-out uninspected raw telemetry (zero extra tuning) or out-of-family unseen environments.

---

## 3. Bounded Repair & Fail-Closed Immutability

- **Phase-1 Immutability:** Once $\mathcal{F}$ ($\Gamma$, $O$, $\mathcal{H}$, $C$, $\subsetneq$, $\delta$) is locked, no repair round may weaken $\Gamma$, drop observations from $O$, or trivialize $\delta$ to force a pass.
- **Bounded Repair Loop (`0..3` rounds):** Up to `3` repair rounds are permitted to fix proof tactics, syntax, or refine $H$.
- **Fail-Closed Rule:** If any obligation remains undischarged after Round `3`, the report MUST declare `STATUS: PARTIAL` or `STATUS: FAILED`, preserve every unproved goal, failing counterexample, or falsified prediction verbatim, diagnose the root cause, and halt claims of full verification.

---

## 4. Machine-Readable Report Format (`hard-to-vary check`)

Every verified report accepted by `hard-to-vary check` MUST conform to the closed-subset grammar below (verified in Lean 4 by `HardToVaryCore` and specified `intent-first` in `specification/`).

### 4.1 Mandatory YAML Status Header

The report MUST begin with a fenced ```` ```yaml ```` block (starting on line 1, closed by ```` ``` ````) containing **exactly** these six keys, each appearing once, in `KEY: value` form with no unknown keys, duplicate keys, or trailing garbage:

```yaml
STATUS: VERIFIED
MODE: DEDUCTIVE
EXECUTED: true
TOOLING: Lean 4.36.0
OBLIGATIONS_DISCHARGED: 5/5
REPAIR_ROUNDS_USED: 0/3
```

Allowed values:

- `STATUS`: `VERIFIED`, `PARTIAL`, or `FAILED`
- `MODE`: `DEDUCTIVE` or `HYBRID_PATHOLOGY`
- `EXECUTED`: `true` or `false`
- `TOOLING`: non-empty single-line string (`none` when `EXECUTED: false`)
- `OBLIGATIONS_DISCHARGED`: `<k>/5` where $k \in \{0, 1, 2, 3, 4, 5\}$
- `REPAIR_ROUNDS_USED`: `<r>/3` where $r \in \{0, 1, 2, 3\}$

### 4.2 Mandatory Structural Sections (Closed Markdown `## ` Headings)

Outside fenced code blocks, the report declares top-level sections using `## <Heading>` lines with non-empty body text beneath each heading. The validator recognizes the exact closed section titles below (case-sensitive, single line, no duplicate required headings):

| Required Heading | Required When | Purpose |
| :--- | :--- | :--- |
| `## Framework` | Always | Locked Phase-1 $\mathcal{F}$ ($\mathcal{L}_{\text{obs}}$, $\mathcal{L}_{\text{theo}}$, $\Gamma$, $O$, $\mathcal{H}$, $C$, $\subsetneq$, $\delta$, manifest/digest) |
| `## Execution Evidence` | Always when `EXECUTED: true` or `STATUS: VERIFIED` | Exact commands run and captured raw `stdout`/`stderr` verdicts |
| `## Code Premise Checks` | Always when `MODE: HYBRID_PATHOLOGY` and `STATUS: VERIFIED` | Machine-checked verification of code-level algebraic/constant/control-flow premises against executing source |
| `## Minimality` | Always when `STATUS: VERIFIED` | Obligation 3 countermodels (`DEDUCTIVE`) or Halpern–Pearl $do$-interventions / subtractive ablations (`HYBRID_PATHOLOGY`) |
| `## Local Rigidity` | Always when `STATUS: VERIFIED` | Obligation 4 $\delta$-perturbation countermodels (`DEDUCTIVE`) or perturbation sweeps & surviving free parameters (`HYBRID_PATHOLOGY`) |
| `## Novel Reach` | Always when `STATUS: VERIFIED` | Obligation 5 $O_{\text{novel}}$ entailment + non-entailment countermodel (`DEDUCTIVE`) or held-out unseen observable verification (`HYBRID_PATHOLOGY`) |
| `## Trusted Computing Base` | Always | Every unproved axiom in $\Gamma$, abstraction/encoding boundary, and adversarial challenges to $\delta$ |
| `## Global Limits` | Always | Where local proofs stop (Quine–Duhem underdetermination outside $\mathcal{H}$, incompleteness, finite-sample limits) |
| `## Falsification Protocol` | Always | Exact empirical or formal observation $\neg O_{\text{novel}} \in \mathcal{L}_{\text{obs}}$ that refutes $H$ |
| `## Fail-Closed Diagnosis` | Always when `STATUS: PARTIAL` or `STATUS: FAILED` | Exact undischarged obligations, preserved counterexamples/failures, and root-cause diagnosis |

### 4.3 Fail-Closed Verdict Invariants

`hard-to-vary check` accepts a report if and only if:

1. The header parses cleanly under §4.1 (exact 6 keys, valid enums, $0 \le k \le 5$, $0 \le r \le 3$).
2. Every required section for the declared `(STATUS, MODE, EXECUTED)` is present exactly once with non-whitespace body content, and no duplicate required headings exist.
3. If `STATUS = VERIFIED`, then `EXECUTED = true`, `TOOLING ≠ "none"`, `OBLIGATIONS_DISCHARGED = 5/5`, and all mode-specific sections (`## Execution Evidence`, `## Minimality`, `## Local Rigidity`, `## Novel Reach`, plus `## Code Premise Checks` when `MODE = HYBRID_PATHOLOGY`) are present and non-empty.
4. If `STATUS = PARTIAL` or `STATUS = FAILED`, then `OBLIGATIONS_DISCHARGED < 5/5` (or an explicit refusal/falsification is recorded under `## Fail-Closed Diagnosis`), and `## Fail-Closed Diagnosis` is present and non-empty.
5. If `EXECUTED = false`, then `STATUS` MUST NOT be `VERIFIED`.
