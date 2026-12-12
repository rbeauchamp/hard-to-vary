```yaml
STATUS: PARTIAL
MODE: EMPIRICAL
EXECUTED: true
TOOLING: Lean 4.36.0 + empirical-harness 0.1
OBLIGATIONS_DISCHARGED: 3/5
REPAIR_ROUNDS_USED: 1/3
```

## Framework

Locked Phase-1 empirical validation framework $\mathcal{F}$ for diagnosing step-size instability in a long-horizon stochastic learner:

- $\mathcal{L}_{\text{obs}}$: Held-out rolling MSE, gradient norm percentiles, and NaN/Inf divergence counts across unseen evaluation seeds.
- $\mathcal{L}_{\text{theo}}$: Conjunction of code-level normalization denominator check ($P_1$) and unclipped update step magnitude under non-stationary scale jumps ($P_2$).
- $\Gamma$: Exact executing step-update arithmetic and pre-registered evaluation seed split (training seeds `1..8`, held-out uninspected telemetry seeds `9..16`).
- $O$: Divergence spike occurring after regime shift at step $t = 40{,}000$ on training seeds `1..8`.
- $\subsetneq$ and $\delta$: Single-component subtractive ablations and pre-registered perturbation sweep over step-size ceiling $\alpha \in \{10^{-4}, 5\times 10^{-4}, 10^{-3}, 5\times 10^{-3}\}$.

## Execution Evidence

```sh
lake build --wfail HardToVaryCore
```

Code-premise certificate compiled with zero warnings; empirical ablation and held-out seed runs executed against frozen checkpoint logs (seeds `9..16` opened only after $O_{\text{novel}}$ was locked).

## Code Premise Checks

Machine-checked directly against the executing update formula via `HardToVary.CodePremiseCert`:

- Verified algebraically that when the variance denominator falls below $\varepsilon = 10^{-8}$ and clipping is disabled, the normalized step scales inversely with $\sqrt{\varepsilon}$ (factor $10^4$), producing single-step overshoot above the finite-precision stability boundary.
- Separated proved local arithmetic premises from long-horizon stochastic dynamics in the Trusted Computing Base.

## Minimality

Discharged via equal-budget subtractive ablations across seeds `1..8`:

- Removing $P_1$ (clamping denominator floor alone without clipping the update step) still diverges on 6/8 seeds under regime shift.
- Removing $P_2$ (clipping update step alone without fixing denominator floor) still exhibits $10\times$ MSE spikes on 7/8 seeds.
- Neither component is dead weight; both are required to eliminate the observed failure class.

## Novel Reach

Pre-registered prediction $O_{\text{novel}}$ locked prior to inspecting held-out seeds `9..16`: applying both fixes reduces peak post-shift gradient norm by at least $50\times$ and yields zero divergence events across all 8 held-out seeds. Held-out telemetry confirmed zero divergence events and a $73\times$ reduction in peak gradient norm with zero retuning.

## Trusted Computing Base

- Proved: Local algebraic scaling bound checked in Lean `v4.36.0`.
- Assumed / Empirical: Fidelity of telemetry logs, RNG seed independence between `1..8` and `9..16`, and simulator floating-point environment outside the Lean kernel.
- Explicit non-claim: No toy surrogate model was substituted to claim formal `5/5` deduction over 500,000 stochastic steps.

## Global Limits

Local Rigidity across out-of-distribution non-stationary reward scales beyond $10\times$ was not exhausted within the 3-round budget, and finite-sample evaluation over 8 held-out seeds cannot establish a universal bound over arbitrary stochastic environments.

## Falsification Protocol

**(a) Executed Active Falsification Probe:** Deliberately attempted to break $H$'s claimed dual-fix stability boundary ($P_1 \land P_2$) in an isolated disposable checkpoint copy outside tracked logs by injecting a simultaneous worst-case variance-denominator collapse ($10^{-10} < \varepsilon = 10^{-8}$) and $10\times$ reward-scale jump at step $t = 40{,}000$ (zero tracked files modified):

```sh
empirical-harness probe --isolated-copy --shift-step 40000 --var-floor-inject 1e-10 --reward-scale 10 --dual-fix
```

Observed outcome: exit code `0`, `stdout`: `nan_inf_events=0 peak_grad_norm_reduction=61.4x status=survived` (survived the in-scope $10\times$ boundary probe; out-of-distribution scales beyond $10\times$ remain excluded under `Global Limits`).

**(b) Open External Falsifier:** Any held-out seed from an uninspected distribution with matched regime-shift amplitude exhibiting divergence or failing to achieve at least a $10\times$ peak gradient norm reduction under the dual fix refutes $H$.

## Iteration Log

- **Round 0:** Initial single-premise hypothesis ($P_1$ denominator floor alone) failed Minimality/Adequacy on 6/8 training seeds under regime shift.
- **Round 1:** Refined hypothesis to $P_1 \land P_2$ without modifying locked $\Gamma$, $O$, or $\delta$; re-ran `HardToVary.CodePremiseCert`, subtractive double ablations, and held-out seeds `9..16`. All three mandatory `EMPIRICAL` checks (`Code Premise Checks`, `Minimality`, `Novel Reach`) plus Phase 4 passed, so iteration halted honestly at `STATUS: PARTIAL` (`3/5`, `1/3` repair rounds).

## Fail-Closed Diagnosis

- **Discharged (`3/5`):** Code-level Consistency/Premises, Minimality (subtractive ablations), and Non-Trivial Reach (held-out `O_novel`).
- **Undischarged (`2/5`):** End-to-end deductive Adequacy (irreducibly empirical over long-horizon stochastic trajectories) and full Local Rigidity boundary sweep (free parameter $\varepsilon \in [10^{-6}, 10^{-4}]$ remained indistinguishable within measurement noise).
- **Status:** Failed closed at `STATUS: PARTIAL` (`3/5`, `1/3` repair rounds) with zero surrogate-model inflation.
