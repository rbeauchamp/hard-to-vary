```yaml
STATUS: VERIFIED
MODE: FORMAL_PROOF
EXECUTED: true
TOOLING: Lean 4.36.0
OBLIGATIONS_DISCHARGED: 5/5
REPAIR_ROUNDS_USED: 0/3
```

## Framework

Locked Phase-1 explanatory framework $\mathcal{F}$ over `HardToVary.Header` validation:

- $\mathcal{L}_{\text{obs}}$: Acceptance or refusal of `(status, executed, tooling)` triples by `HardToVary.Validate.validateReport`.
- $\mathcal{L}_{\text{theo}}$: Conjunction of `ValidToolingString tooling` ($P_1$) and `¬ IsNoneTooling tooling` ($P_2$) under `status = .verified`.
- $\Gamma$: Definitions of `ValidToolingString`, `IsNoneTooling`, and `ValidReport` in `HardToVarySpecification.Records`.
- $O$: Every `VERIFIED` report with `"none"` or `"None"` or empty `""` tooling is refused.
- $\mathcal{H}$, $\subsetneq$, $\delta$: Subsets of $\{P_1, P_2\}$ and single-premise weakenings (`IsNoneTooling` replaced by exact lowercase equality `tooling = "none"`).

## Execution Evidence

```sh
cd specification && lake build --wfail HardToVarySpecification.Adequacy HardToVarySpecification.Refinement
```

Raw verdict: `Build completed successfully`, zero warnings, zero `sorry`, standard axioms `[propext, Classical.choice, Quot.sound]` only.

## Minimality

Every strict sub-hypothesis $H' \subsetneq \{P_1, P_2\}$ admits an explicit countermodel failing $O$:

- Dropping $P_1$ (`ValidToolingString`): `tooling := ""` satisfies $P_2$ (`¬ IsNoneTooling ""`) yet violates $O$.
- Dropping $P_2$ (`¬ IsNoneTooling`): `tooling := "None"` satisfies $P_1$ (`ValidToolingString "None"`) yet violates $O$.

## Local Rigidity

Replacing `¬ IsNoneTooling tooling` with the weaker exact lowercase check `tooling ≠ "none"` in $\delta(H)$ admits the concrete countermodel `tooling := "None"` (and `"NONE"`), breaking $O$ as proved in `HardToVarySpecification.Adequacy.validateReport_refuses_verified_mixedCase_none`.

## Novel Reach

Hypothesis $H$ entails the novel observable $O_{\text{novel}}$: `VERIFIED` reports with mixed-case `"nOnE"` tooling are refused without adding any special-case rule to $H$. Meanwhile $\Gamma \cup \{O_{\text{lowercase}}\}$ alone does not entail $O_{\text{novel}}$, witnessed by an exact-lowercase checker accepting `"nOnE"`.

## Trusted Computing Base

- Lean `v4.36.0` kernel and standard axioms (`propext`, `Classical.choice`, `Quot.sound`).
- `Char.toLower` ASCII case-folding semantics in Lean's `Init` library.
- Thin CLI I/O wrapper `HardToVary.CLI` outside `HardToVaryCore`.

## Global Limits

This proof covers the closed grammar and validation predicates in `HardToVaryCore`. It does not prove that a human or agent truthfully ran the external solver named in `TOOLING`; that honesty boundary stays outside the static report validator.

## Falsification Protocol

**(a) Executed Active Falsification Probe:** Deliberately attempted to break $H$'s claimed enforcement boundary across the unproved `HardToVary.CLI` stdin/audit wrapper by piping a mutated in-memory copy of this report with `TOOLING: nOnE` directly into the compiled validator (zero tracked files modified):

```sh
sed 's/^TOOLING: .*/TOOLING: nOnE/' examples/formal-proof/report.md | ./.lake/build/bin/hard-to-vary check --no-record -
```

Observed outcome: exit code `1`, `stderr`: `hard-to-vary: validation: STATUS is VERIFIED but TOOLING is 'none'`.

**(b) Open External Falsifier:** A single counterexample report with `STATUS: VERIFIED` and `TOOLING: nOnE` (or any case variant of `none` or empty/whitespace-only tooling) accepted with exit code `0` by `hard-to-vary check` / `hard-to-vary audit` refutes $H$.
