# Governance

## Plain-English Overview

Hard to Vary holds high-stakes explanations to real proofs and tests, and its governance follows the same rule: fixes, proofs, docs, specifications, and releases move through peer review and automated checks without extra ceremony. Work pauses for human owners only on an irreversible leak or loss, weakened verification or security guarantees, or a peer review deadlock—never bypassed administratively or backed by made-up quotes.

## Roles and Peer Review

- **Code Owners:** `@rbeauchamp` (owner) and `@richardzip` via [`.github/CODEOWNERS`](.github/CODEOWNERS) (`* @rbeauchamp @richardzip`).
- **Automated Peer Review & Auto-Merge:** PRs use `@rbeauchamp` <-> `@richardzip` agent-to-agent peer review and `gh pr merge --auto --squash` under the `1`-approval `main` ruleset (GPG-signed commits, squash-only history, resolved threads, stale-review dismissal, required CI, CodeQL). Direct pushes to `main` and `--admin` bypasses are forbidden.
- **CI & Security Workflows:** [`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs cross-platform Lean/Regula/`spec-check`/`lean-no-comments`/plugin-hygiene verification (`verify`), SHA-256-pinned workflow linting and security auditing (`lint-workflows` via `actionlint` and `zizmor`), and pull-request dependency scanning (`dependency-review` via `actions/dependency-review-action`), while [`.github/workflows/scorecard.yml`](.github/workflows/scorecard.yml) publishes JSON-only OpenSSF Scorecard results on `main` pushes, branch-protection changes, and a daily schedule.
- **Community & Security:** Follow [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) ([MIT](LICENSE)); report security or soundness flaws privately via [SECURITY.md](SECURITY.md).

## Human-Owner Escalation Boundaries

Pause approval and escalate to `@rbeauchamp` and `@richardzip` **only** on:

1. **Un-revertible leak or loss doors:** Exposing secrets, private/org identifiers, or local paths, or destructive repo/history loss.
2. **Weakening guarantees:** Loosening Lean-first proofs, `tests_as_evidence: forbid`, `regula`, `lean-no-comments`, `lean-intent`, supply-chain pinning, or security/TCB boundaries.
3. **Peer deadlock:** A peer review disagreement unresolved after `>= 2` rounds.

No file path carries a human lock, and no prior GitHub issue is required before specification or schema changes.

## Honest Attribution

Never fabricate, backdate, or rewrite human owner confirmations or `by <owner>` / `as owner` quotes. Label peer-reviewed and agent-derived refinements honestly without mandatory confirmation stops (`lean-intent` opt-in confirmation mode keeps verbatim confirmations in [specification/confirmation.md](specification/confirmation.md) and rejects `OwnersLog` fail-closed; see [specification/README.md](specification/README.md)).

## Technical Invariants & Releases

- **Invariants:** Preserve Lean-first proofs (`HardToVaryCore`, `tests_as_evidence: forbid`), `regula`, `lean-no-comments` (`0`), `specification/` `spec-check`, zero Python, and `agy plugin validate --strict .` (no root `AGENTS.md`).
- **Dependencies:** Pin `regula`, `lean-intent`, and `lean-no-comments` to immutable GPG-signed SemVer tags (lockfile SHAs / `no-comments.pin` SHA-256) with a PR diff review.
- **Releases:** Land SemVer version + [CHANGELOG.md](CHANGELOG.md) bumps via a peer-reviewed, CI-green PR on `main`, then push a GPG-signed `v*` tag ([release.yml](.github/workflows/release.yml) publishes checksums and SLSA provenance). No separate human sign-off is required; unreviewed tags remain forbidden.
