# DIFF review: Astro 7.5.1 and Wrangler 4.173.1 in the starter (karero/croftweaver#685)

Gate: DIFF, High depth (the change edits the starter's deploy script). Seats: Codex and GLM 5.3
every round, fresh-eyes (Claude Opus) in rounds 1 to 3. Plan gate:
`REVIEW-plan-2026-12-15-deps-astro-7.5-wrangler-4.173.md`.

## Round 1 (head 347132fa, base 393940a5)

BUG/RISK/NIT: Codex 1/0/0, GLM 0/1/1, fresh-eyes 0/0/6. Evidence: `make check` exit 0,
`tests/check_deploy.sh` after `npm ci` exit 0, `npm audit` 0 vulnerabilities, resolved versions.

| ID | Sev | Source | Where | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| D1-01 | BUG | Codex; fresh-eyes (NIT) | `docs/BUGLOG.md` row, PLAN.md Not covered | "A site takes the new `deploy.sh` with its next toolkit sync": `whats-new.sh` only reports `deploy.sh` (tracked, no site path); the owner merges it | fixed | both now say the owner merges the change `whats-new.sh` reports; refreshing the skills does not |
| D1-02 | RISK | GLM; fresh-eyes (NIT) | `tests/check_deploy.sh` banner loop | the exact-text grep fails falsely if `deploy.sh` adds an argument to `wrangler deploy` | fixed | anchored `grep -qE "^stand-in wrangler $w( .*)? \(banner hidden: true\)\$"`; matches with an added argument, refuses `deployx`, `preview` for `deploy`, trailing text and `no`; `check_deploy.sh` exit 0 |
| D1-03 | NIT | GLM; fresh-eyes | `astro-7.4.13-to-7.5.1-changes.txt` | ends on an empty `@astrojs/compiler-rs@0.6.0` section | fixed | one line: no entries captured, the installed package ships no CHANGELOG.md |
| D1-04 | NIT | fresh-eyes | plan trail, gate total | 959,867 already holds fresh-eyes rounds 2 and 3; adding 417,409 counts them twice | fixed | `runs.tsv` gate 20261215T031911Z-48463: rounds 2 and 3 fresh-eyes logged with tokens, round 1 without; total 1,095,730 |
| D1-05 | NIT | fresh-eyes | `lockfile-changes.txt` | "required by" on second copies lists every dependent of the name, not of the copy | fixed | the four second-copy lines now say "packages that depend on the name (not only this copy)" |
| D1-06 | NIT | fresh-eyes | plan trail, last line | the red-team skip reason covers the variable, not the Wrangler bump | fixed | the line now gives a reason for the bump too, marked as a judgment |

Tokens: Codex 142,619 (212 s), GLM 91,456 (307 s), fresh-eyes 223,529 (627 s; logged as 216,290
and 551 s from its interim notice).

## Round 2 (head d32108f3, the round 1 fixes only)

BUG/RISK/NIT: Codex 0/0/0, GLM 0/0/1, fresh-eyes 0/0/4. Fresh-eyes reran the banner pattern on
sample lines and `check_deploy.sh` with added arguments (exit 0) and with M3 and M8 (exit 1).

| ID | Sev | Source | Where | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| D2-01 | NIT | fresh-eyes | `check-deploy-mutations.txt` header | "on this commit's check_deploy.sh" no longer names the test the runs used | fixed | header names 2c65f19c; M1 to M4, M7 and M8 rerun on d32108f3, each exit 1, unchanged exit 0, added to the file |
| D2-02 | NIT | fresh-eyes | PLAN.md Rollback | "a site that synced in between" repeats D1-01's claim | fixed | "a site whose owner merged the new `deploy.sh` in between" |
| D2-03 | NIT | fresh-eyes | plan trail, last line | "reaches Cloudflare's login code" cites a changes file with no login entry | fixed | now: the bump replaces Wrangler's code, login included, though its changes list nothing about login |
| D2-04 | NIT | fresh-eyes | this trail | round 1 gave fresh-eyes tokens only | fixed | round 1 tokens line above |
| D2-05 | NIT | GLM | `docs/BUGLOG.md` row | "A site gets it" can read as the whole bundle; the pins come from a site's own Dependabot | fixed | "A site gets the new `scripts/deploy.sh` only when…" |

Tokens: Codex 51,752 (91 s), GLM 16,913 (161 s), fresh-eyes 125,442 (253 s). `make check` failed
on 25,414 untracked files under the starter's `node_modules` (an `npm ci` made for the evidence);
the template-coverage check counts them. Removed before the next run.

## Wording pass (head 8f1e9dfd, the round 2 fixes; Codex alone)

`make check` exit 0 after removing the starter's `node_modules`.

| ID | Sev | Source | Where | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| W-01 | RISK | Codex | plan trail, last line | "a red team could only reread the changes" is unsupported: nobody compared Wrangler's login code | fixed | the line now says the login code was not compared and stays unassessed, and leaves the red team to the maintainer |
