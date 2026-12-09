# Hard to Vary

[![CI](https://github.com/rbeauchamp/hard-to-vary/actions/workflows/ci.yml/badge.svg)](https://github.com/rbeauchamp/hard-to-vary/actions/workflows/ci.yml) [![Latest Release](https://img.shields.io/badge/release-v0.2.0-blue)](https://github.com/rbeauchamp/hard-to-vary/releases/latest) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE) [![Antigravity Plugin](https://img.shields.io/badge/Antigravity-plugin-0f172a)](plugin.json)

An Antigravity plugin that stops you and your coding agent from settling for fluent, hand-waving stories when something important breaks—production outages, security flaws, stubborn experiments, or costly design bets. Install it in one command, plug it in, and go; it stays completely out of the way on routine edits.

## Overview

Inspired by David Deutsch's idea that good explanations are hard to vary—change a real part of the cause and the story breaks—this plugin turns formal logic, causal testing, and unseen-case prediction into a structured audit your agent runs before calling a high-stakes diagnosis done. It checks code claims against the source, runs up to three honest revision rounds when checks fail, and halts honestly instead of faking a pass.

Your agent picks the right track automatically (see the [full specification](SPEC.md) for details):

- **Empirical:** For production incidents, simulations, noisy experiments, and real-world software systems where you want code checks, causal ablations, perturbation sweeps, and predictions tested on unseen data instead of hand-waving.
- **Formal proof:** For security boundaries, parsers, protocols, and formal specifications where a solver or proof assistant can check the exact rules end to end.

## Quick Install (1 Step)

```sh
agy plugin install https://github.com/rbeauchamp/hard-to-vary
```

That's it. Plug it in and go—no configuration or extra setup needed.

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

- Full specification, CLI reference, Lean verification stack, and Trusted Computing Base: [SPEC.md](SPEC.md)
- Worked example reports: [Empirical example](examples/empirical/report.md) · [Formal proof example](examples/formal-proof/report.md)
- Contributing & documentation ownership: [CONTRIBUTING.md](CONTRIBUTING.md)
- Security, governance & conduct: [SECURITY.md](SECURITY.md) · [GOVERNANCE.md](GOVERNANCE.md) · [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
- Licensed under the [MIT License](LICENSE).
