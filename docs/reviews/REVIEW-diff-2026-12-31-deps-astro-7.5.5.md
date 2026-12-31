# DIFF review: Astro 7.5.5, node-html-parser 9.1.0 and a `ws` override in the starter

Base `3b804f56` · depth: Normal (a dependency bump in shipped code) · verdict: CLEAN · authority
used: WORKTREE-WRITE, BRANCH-COMMIT and POST AUTHORITY, as this session's own worktree, branch
and PR.

No plan gate: a dependency bump. The short plan and the evidence went to the reviewers with the
diff.

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `770fe750` | full, `3b804f56...770fe750`, with evidence | Codex alone (REVIEW-RULES), `gpt-6.1-sol`, read-only; fresh-eyes, Claude Sonnet | Codex 73 s, 51,890; fresh-eyes 125 s, 141,846 | Codex 0/0/0; fresh-eyes 0/0/1 |
| wording pass | `b2575ed6` | delta since `770fe750`, no evidence file | Codex, `gpt-6.1-sol`, read-only | 53 s, 32,967 | 0/2/0 |

| ID | Sev | Source | Where | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| D1-01 | NIT | fresh-eyes | `docs/BUGLOG.md`, the release-note row | the `npm install astro@^7.5.5` step would take a site on Astro 6 across a major version | fixed (locally_verified; prose re-check found no contradiction) | the row now sends such a site to `docs/UPGRADING.md` first |
| W-01 | RISK | Codex | the same row | the three Astro fixes have no evidence in front of this seat | refuted | `gh api repos/withastro/astro/security-advisories`: GHSA-9wjq-c82m-jcjc, GHSA-jhmh-4879-hhgp and GHSA-vc6h-vqwg-c3rj, published 2026-12-30, `astro <= 7.5.3`, fixed in 7.5.4; the lockfile resolves 7.5.5 |
| W-02 | RISK | Codex | the same row | nothing shows `wrangler dev` uses a fixed `ws` | refuted | Dependabot alert 23: fixed in 8.23.2; `npm ls` on the scaffold: `wrangler@4.177.0` → `miniflare@5.20261217.1` → `ws@8.23.4`, and no other `ws` |

Checks on a scaffold made from `770fe750` (kept outside the repo):

- `npm ci`, `npm run check` (0 errors), `npm run build`, Playwright 106 passed, 2 skipped (no
  second language, no positioning terms), `npm audit` with and without dev packages 0.
- `wrangler deploy --dry-run` exit 0. `wrangler dev`: a throwaway WebSocket Worker echoed a 5-byte
  and a 70,000-byte message on `ws` 8.23.1 and 8.23.4. On both, the probe then hung until its
  20 s limit, as the Worker does not answer the close.
- `dist/` is identical to a build from `main`'s lockfile.
- An existing site's steps, on an install from `main`'s lockfile: add the override, `npm install
  astro@^7.5.5 node-html-parser@^9.1.0` → `ws` 8.23.4, audit 0.
- The starter's CI scripts run by hand, exit 0: the make-icons, favicon-guard, Playwright-config
  and browser-check tests, `check_analytics_gate.sh`, `check_deploy.sh`, `check_ship_push.sh`
  (its fake-terminal cases skipped here). The CI steps that change config first were not run by
  hand.
- After round 1: a package asking for `ws` 9.0.0 under `miniflare` got 8.23.4 with the override,
  so the row on dropping it is right that it replaces a newer request too.

Follow-ups: none beyond the two BUGLOG rows the change adds.
Notes: round 1 had Codex's four UNVERIFIABLE questions, none of which became a finding.
