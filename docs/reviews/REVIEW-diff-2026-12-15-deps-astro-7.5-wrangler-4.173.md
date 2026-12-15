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

Fresh-eyes: 223,529 tokens, 627 s (logged as 216,290 and 551 s from its interim notice).
