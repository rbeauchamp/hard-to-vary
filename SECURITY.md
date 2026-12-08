# Security Policy

## Plain-English Overview

`hard-to-vary` is a Lean-first verification library, CLI validator (`hard-to-vary`), and Antigravity plugin designed to prevent weak, vacuous, or goalpost-shifted explanations from passing as verified. A security or soundness bug in `hard-to-vary` is anything that lets a malformed, unexecuted, or invalid explanation report pass `hard-to-vary check`, bypasses a pinned checksum during release installation, or compromises a user's machine through crafted inputs or plugin scripts.

## Reporting a Vulnerability

Please report security and soundness vulnerabilities **privately** using [GitHub's private vulnerability reporting for rbeauchamp/hard-to-vary](https://github.com/rbeauchamp/hard-to-vary/security/advisories/new).

- **Do not** open public issues, pull requests, or comments describing unpatched vulnerabilities, soundness bypasses, or exploit inputs.
- Include the affected commit or release tag, minimal reproduction steps or input file, observed versus expected behavior, and the affected security or soundness boundary.
- Maintainers respond on a best-effort basis with no contractual SLA.

## In-Scope Vulnerability Classes

- **Validator soundness bypasses:** Any crafted report accepted as `VERIFIED` by `hard-to-vary check` while violating the specification (`SPEC.md` and `specification/`), such as missing required sections, out-of-range obligation/repair counts, duplicate/spoofed YAML keys, or Mode-B reports lacking code-premise, minimality, or $O_{\text{novel}}$ verification.
- **Proof-boundary or specification bypasses:** Any `sorry`, unauthorized axiom, panic, or disconnect between `HardToVaryCore` theorems and the executing `hard-to-vary` CLI binary.
- **Supply-chain or installer integrity flaws:** Checksum verification bypasses, symlink/path-traversal writes, or shell injection in `scripts/hard-to-vary.sh` or `.github/workflows/`.
- **Plugin validation or hygiene regressions:** Hidden execution paths or unescaped inputs in plugin assets.

## Out-of-Scope / Trusted Computing Base Assumptions

As documented in [README.md](README.md#trusted-computing-base-and-boundaries) and [SPEC.md](SPEC.md), the following lie in the explicit Trusted Computing Base rather than `hard-to-vary`'s proved guarantees:

- Lean 4's kernel (`leanprover/lean4:v4.36.0`), standard axioms (`propext`, `Classical.choice`, `Quot.sound`), and C compiler/linker.
- The semantic honesty of external tool outputs or held-out empirical measurements pasted into a Mode-B report (the validator verifies structural completeness and contract invariants, not physical reality outside the host).
- Antigravity's own plugin loader and host OS security boundaries.

## Release Verification

Official releases are built by [`.github/workflows/release.yml`](.github/workflows/release.yml) from GPG-signed SemVer tags (`v*`) protected by GitHub tag rulesets, and publish `SHA256SUMS.txt` alongside release binaries (`darwin-arm64` and `linux-x86_64`) and the plugin archive with GitHub artifact provenance attestations. Verify any downloaded release binary against `SHA256SUMS.txt` and `gh attestation verify` before execution.
