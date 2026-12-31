# Hard to Vary

[![CI](https://github.com/rbeauchamp/hard-to-vary/actions/workflows/ci.yml/badge.svg)](https://github.com/rbeauchamp/hard-to-vary/actions/workflows/ci.yml) [![Latest Release](https://img.shields.io/github/v/release/rbeauchamp/hard-to-vary)](https://github.com/rbeauchamp/hard-to-vary/releases/latest) [![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/rbeauchamp/hard-to-vary/badge)](https://scorecard.dev/viewer/?uri=github.com/rbeauchamp/hard-to-vary) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE) [![Antigravity Plugin](https://img.shields.io/badge/Antigravity-plugin-0f172a)](plugin.json)

An explanation that fits the symptoms in front of you can still be easy to vary: carrying unchecked premises, spare moving parts, or unrefuted rivals—and occasionally subtle hallucinations. Hard to Vary is an Antigravity plugin that puts high-stakes diagnoses through rigorous error correction and falsification before your coding agent calls them done, while staying silent on routine edits.

## Overview

Built around Deutsch's hard-to-vary criterion and Popperian falsification, the plugin checks code premises against the source, tests competing explanations on unseen evidence, runs up to three bounded repair rounds without moving the goalposts, and halts fail-closed if a claim cannot survive refutation (see [SPEC.md](SPEC.md) for the full protocol):

- **Empirical:** For production incidents, simulations, noisy experiments, and real-world software—source-checked premises, causal ablations, perturbation sweeps, and rival-splitting predictions on unseen data.
- **Formal proof:** For security boundaries, parsers, protocols, and formal specifications—end-to-end checks in a solver or proof assistant where exact semantics can be verified directly.

## Quick Install (1 Step)

```sh
agy plugin install https://github.com/rbeauchamp/hard-to-vary
```

No configuration or extra setup needed.

### Updating

Antigravity does not auto-update plugins installed from a GitHub URL. To upgrade to a newer release, reinstall manually:

```sh
agy plugin uninstall hard-to-vary && agy plugin install https://github.com/rbeauchamp/hard-to-vary
```

## Usage

- **Automatic on high-stakes diagnoses:** Once installed, the plugin stays silent on routine edits and activates automatically when your agent investigates a major failure, security root cause, or costly design bet.
- **On demand:** Invoke `/verify-explanation` whenever you want a full hard-to-vary audit of a claim or incident:

```text
/verify-explanation Why did our checkout worker stall under peak load?
```

## Learn More & License

- Project intent, routing rationale, TCB honesty, and Radical Simplicity: [INTENT.md](INTENT.md)
- Full specification, CLI reference, Lean verification stack, and Trusted Computing Base: [SPEC.md](SPEC.md)
- Worked example reports: [Empirical example](examples/empirical/report.md) · [Formal proof example](examples/formal-proof/report.md)
- Contributing & documentation ownership: [CONTRIBUTING.md](CONTRIBUTING.md)
- Security, governance & conduct: [SECURITY.md](SECURITY.md) · [GOVERNANCE.md](GOVERNANCE.md) · [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
- Licensed under the [MIT License](LICENSE).
