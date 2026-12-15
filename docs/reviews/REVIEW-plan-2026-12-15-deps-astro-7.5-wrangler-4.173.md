# PLAN review: Astro 7.5.1 and Wrangler 4.173.1 in the starter (2026-12-15)

The plan is `docs/reviews/deps-astro-7.5-2026-12-15/PLAN.md`, with its evidence beside it. High
depth: the change edits `scripts/deploy.sh`, and Wrangler handles logins. Codex and GLM 5.3 every
round, plus the host's fresh-eyes pass (an Opus subagent that did not write the plan) in round 1.
Gate `20261215T031911Z-48463`.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 3 / 2 / 0 | the guard passes when the caller exports the variable, and skips with an unusual `site:` line; three overclaims (Markdown coverage, "up to the upload", "changes nothing else") |
| 1 | GLM 5.3 | 0 / 2 / 3 | Node minimums not in the evidence; the variable may hide later warnings; the croftweaver.com build used another vite; per-call check; "every run" wider than the capture |
| 1 | fresh-eyes | 1 / 4 / 2 | the variable also hides the version line; the env leak; Pages uploads still show the warning; no test builds Markdown; `preview` neither captured nor tested |

Tokens and time: Codex 66,480 (133 s), GLM 20,923 (116 s), fresh-eyes 135,863 (196 s; logged
without its token figure, which arrived after the log line).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | Codex, fresh-eyes | `check_deploy.sh`'s `run()` keeps the caller's `WRANGLER_HIDE_BANNER`, so the guard passes with the fix removed | fixed: `run()` removes it; the test fails with the fix removed while the caller exports it |
| F1-02 | RISK | Codex, fresh-eyes | the check sat in the `site-one` case, skipped when `site:` is written another way, and `preview` had no check | fixed: `deploy:live` and `deploy:preview` each run against the stand-in, outside the address cases; the test fails when only `live` sets the variable |
| F1-03 | BUG | Codex, fresh-eyes | "Markdown is exercised by the kit's own tests": no kit test builds Markdown | fixed: one Markdown page built under both versions, output identical (`markdown-check-page.md`); the plan says no kit test builds Markdown |
| F1-04 | BUG | Codex | "everything up to the upload" overstates what ran | fixed: Not covered says where each run stops |
| F1-05 | BUG | Codex, fresh-eyes | "changes nothing else": the version line also goes | fixed: the plan and `deploy.sh`'s header list what 4.173.1's code hides with the variable |
| F1-06 | RISK | GLM | the Node minimums had no support in the evidence | fixed: `registry-facts.txt` |
| F1-07 | RISK | GLM | the variable hides more than this warning, and later Wrangler versions may add more | fixed: what it hides read in `cli.js` and listed; `deploy.sh`'s header asks for a re-read when the pin moves |
| F1-08 | RISK | fresh-eyes | Pages uploads (`npx wrangler pages deploy`) and `npx wrangler login` still show the warning | fixed in the claim: Not covered and the BUGLOG row name them; the documented commands are left as they are |
| F1-09 | RISK | fresh-eyes | `preview` was never captured | fixed: `wrangler-4.173.1-preview-no-login.txt`, with and without the variable |
| F1-10 | NIT | GLM | the croftweaver.com build resolved vite 8.4.3 | fixed: the plan says what that comparison supports |
| F1-11 | NIT | GLM | a check per Wrangler call | fixed by F1-02: each command is checked |
| F1-12 | NIT | GLM, fresh-eyes | "every run in a coding-agent session" is wider than the capture | fixed: quotes the release note and names what the captures show |
| F1-13 | NIT | fresh-eyes | the test header described the check as the test's own behaviour | fixed |
| F1-14 | NIT | fresh-eyes | `deploy.sh`'s header said the banner tells the AI to install a CLI | fixed: "suggests" |
