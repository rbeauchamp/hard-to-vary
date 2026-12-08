# Hard-to-Vary Mission-Critical Explanation Gate

The `hard-to-vary` plugin provides the `verify-explanation` skill and Lean 4 verification toolset (`HardToVary` + `hard-to-vary check`) for producing and mechanically auditing **hard-to-vary explanations** grounded in Consistency, Adequacy, Minimality, Local Rigidity, and Non-Trivial Reach.

## Strict Mission-Critical Activation Gate

Do **not** invoke `verify-explanation` for routine code edits, trivial bug fixes, compiler/lint errors, or ordinary pull request summaries. Load the `verify-explanation` skill **only** when an explanation drives a high-cost, multi-week, scientific, or trust-boundary decision:

1. **Post-diagnostic scientific autopsies** explaining why an agent, model, or complex system failed before changing its architecture or selecting research directions.
2. **Pre-formalization discovery or clearance claims** explaining *why* a candidate mechanism works, proving no sub-component is dead weight, and stating an empirical refuter before investing formalization effort.
3. **Trust-boundary, soundness, or security root-cause analyses** explaining why a verifier bypass, proof hole, security advisory, or CI integrity failure occurred and why the repair closes the entire defect class.
4. **Explicit user invocation** (`/verify-explanation` or a direct request to formally verify an explanation).

## Mandatory Mode Routing (Preventing Surrogate-Model Theater)

- **Mode A (`FORMAL_PROOF` — Verification, "Did we build it right?"):** Use for discrete, logical, static-analysis, security, or formal-specification domains where Lean 4, Z3, or another solver directly models the real system without simplifying away the hard behavior. Discharge all 5 obligations mechanically over the real semantics.
- **Mode B (`EMPIRICAL` — Validation, "Did we build the right thing / how does reality behave?"):** Use for stochastic, long-horizon, or empirical dynamical systems (such as continual-learning agents or physical/experimental traces). Never fabricate a toy surrogate model to print `VERIFIED 5/5`; instead machine-check every code-level algebraic premise against the real source, discharge Minimality via Halpern-Pearl counterfactual interventions or equal-budget subtractive ablations, probe Local Rigidity via pre-registered perturbation sweeps, and verify at least one Non-Trivial Reach prediction ($O_{\text{novel}}$) against held-out uninspected observables.

## Mandatory Bounded Iteration & Fail-Closed Checking

- On any failing required check, agents **MUST** iterate up to `3` bounded repair rounds (never weakening locked $\Gamma$, $O$, or $\delta$) before emitting `PARTIAL`/`FAILED`, recording each round in `## Iteration Log`.
- Executed non-`VERIFIED` `FORMAL_PROOF` reports must either exhaust `3/3` repair rounds or declare `EARLY_STOP: PROVED_IMPOSSIBLE | EXTERNAL_BLOCKER`. In `EMPIRICAL` mode, once all mandatory empirical checks (`Code Premise Checks`, `Minimality`, `Novel Reach`, plus Phase 4) pass, finish cleanly without fake extra loops.
- Start new reports with `scripts/hard-to-vary.sh init --mode formal-proof|empirical` and validate every finished report with `scripts/hard-to-vary.sh check <report.md>` (inspect local history trends via `scripts/hard-to-vary.sh stats`).
