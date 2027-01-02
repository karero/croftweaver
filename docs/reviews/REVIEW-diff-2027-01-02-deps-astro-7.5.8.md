# DIFF review: Astro 7.5.8 in the starter

Base `432576f3` · depth: Normal (a dependency bump in shipped code) · verdict: CLEAN · authority
used: WORKTREE-WRITE, BRANCH-COMMIT and POST AUTHORITY, as this session's own worktree, branch
and PR.

No plan gate: a dependency bump. The short plan and the evidence went to the reviewers with the
diff.

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `a684ffdc` | full, `432576f3...a684ffdc`, with evidence | Codex alone (REVIEW-RULES), `gpt-6.1-sol`, read-only; fresh-eyes, Claude Sonnet | Codex 122 s, 57,852; fresh-eyes 51 s, 97,406 | Codex 0/3/0; fresh-eyes 0/0/0 |

| ID | Sev | Source | Where | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| D1-01 | RISK | Codex | `docs/BUGLOG.md`, the release-note row | no primary record for the six Astro fixes | refuted | `gh api repos/withastro/astro/security-advisories/<id>`, package `astro`: GHSA-jhmh-4879-hhgp, GHSA-vc6h-vqwg-c3rj, GHSA-9wjq-c82m-jcjc (<= 7.5.3, fixed 7.5.4), GHSA-j5fq-ph8w-w355 (<= 7.5.4, fixed 7.5.5), GHSA-9f8w-mgxw-835f (< 7.5.5, fixed 7.5.5), GHSA-v2f4-925c-4gpg (<= 7.5.6, fixed 7.5.7); fresh-eyes counted the same six on its own |
| D1-02 | RISK | Codex | the same row | no primary record for the `@astrojs/react` fix | refuted | the same call for GHSA-wmgq-q7r6-qv7h: `@astrojs/react` >= 2.0.1, <= 7.1.11, fixed 7.1.12 |
| D1-03 | RISK | Codex | the same row (text from #723) | nothing shows `ws` is fixed or that `wrangler dev` loads it | refuted | `gh api /advisories/<id>`: GHSA-rx28-c24h-x234 and GHSA-w7p6-25gg-jppr fixed in 8.23.2, GHSA-8862-65x6-997w and GHSA-25qv-j4h4-x525 in 8.23.4; on the test site, `ws` resolved from `miniflare` is 8.23.4 |

Checks on a site made from the changed starter (kept outside the repo):

- `npm ci`, `npm run check` (0 errors), `npm run build`, Playwright 110 passed, 2 skipped,
  `wrangler deploy --dry-run` exit 0. `npm audit` on the lockfile, with and without dev packages: 0.
- `dist/` is identical to a build from `main`'s starter, apart from the commit id in `build.txt`.
- The existing site's steps, on 0.43's `package.json` and lockfile: seven lockfile entries change,
  `ws` 8.23.4, audit 0. Fresh-eyes repeated this with the same result.
- With the Keystatic packages added to that copy, the line with `@astrojs/react` installed 7.1.13
  without a peer conflict. The editor was not opened.

Follow-ups: none.
