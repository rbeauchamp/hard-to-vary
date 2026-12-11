# Hard-to-Vary Mission-Critical Explanation Gate

Load `skills/verify-explanation/SKILL.md` **only** for high-stakes explanations—never for routine code edits, trivial bugs, lint errors, or ordinary PRs:

1. Production incidents or complex system autopsies before redesigning a service, simulation, or agent.
2. Trust-boundary, soundness, or security root-cause analyses proving why a defect occurred and why the fix closes the defect class.
3. Costly architecture or pre-formalization discovery claims before committing weeks of implementation or proof work.
4. Explicit user requests (`/verify-explanation`).

## Mode Routing & Fail-Closed Execution

- **`FORMAL_PROOF`:** Security boundaries, parsers, protocols, and formal specs checked end-to-end in Lean 4, Z3, or TLA+; on defect, soundness, or spec audits, attempt to prove the Steelman / Existing-Sufficiency Rival ($H_0$) first, include representation/order perturbations in $\delta$, and check proposed resolutions against primary type and invariant definitions.
- **`EMPIRICAL`:** Production systems, simulations, noisy experiments, or adaptive agents—never fake `VERIFIED 5/5` via a toy surrogate; check code premises against source, run causal ablations and perturbation sweeps, and test rival-splitting predictions on unseen data.
- **Active Falsification, Bounded Repair & Validation:** Before finalizing any executed report, run at least one isolated boundary-falsification probe trying to break $H$'s claimed enforcement scope and record its raw command/outcome alongside the open external falsifier in `## Falsification Protocol`. On any failing check or falsifying probe, iterate up to `3` bounded repair rounds (never weakening locked $\Gamma$, $O$, or $\delta$), record repairs in `## Iteration Log`, and declare `EARLY_STOP` only if proved impossible or externally blocked. Start reports with `scripts/hard-to-vary.sh init --mode formal-proof|empirical`, audit with `scripts/hard-to-vary.sh check <report.md>`, and inspect trends with `scripts/hard-to-vary.sh stats`. See `SPEC.md` for normative rules.
