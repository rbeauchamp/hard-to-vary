# Support

## Plain-English Overview

Need help installing the `hard-to-vary` Antigravity plugin, building the Lean 4 library and CLI, or applying Mode A / Mode B to a mission-critical explanation? Start with the quick checks below before opening an issue.

## Before Opening an Issue

1. **Installation and upgrades:** Check [README.md](README.md#quick-install-1-step) for the one-step Antigravity install (`agy plugin install https://github.com/rbeauchamp/hard-to-vary`) and manual update command, [SPEC.md](SPEC.md#44-cli-commands-launcher--privacy-safe-history-telemetry) for the native CLI launcher and Lean 4 fallback build, and [CONTRIBUTING.md](CONTRIBUTING.md#local-verification-commands) for full local Lean 4 build and verification commands.
2. **Protocol and mode selection:** Check [SPEC.md](SPEC.md) to verify whether your domain belongs in **Mode A (`FORMAL_PROOF`)** or **Mode B (`EMPIRICAL`)** and confirm all mandatory YAML header keys and report headings.
3. **Validator errors:** Run `./scripts/hard-to-vary.sh check <report.md>` (or `lake exe hard-to-vary check <report.md>`) and read the fail-closed diagnostic output—each error names the exact missing field, range bound, or structural obligation.
4. **Plugin validation:** Run `agy plugin validate --strict .` to verify plugin structure.

## Where to Get Help

- **Bug reports (validator, Lean proofs, CLI, or plugin):** Open a [Bug Report](https://github.com/rbeauchamp/hard-to-vary/issues/new?template=bug_report.yml).
- **Feature requests (including community PRs for additional agent harnesses or domain adapters):** Open a [Feature Request](https://github.com/rbeauchamp/hard-to-vary/issues/new?template=feature_request.yml).
- **Security or soundness vulnerabilities:** Report privately via [GitHub Private Vulnerability Reporting](https://github.com/rbeauchamp/hard-to-vary/security/advisories/new) per [SECURITY.md](SECURITY.md) — never in public issues.

## Maintenance Expectations

This repository is maintained on a best-effort basis by [@rbeauchamp](https://github.com/rbeauchamp) with no contractual SLA.
