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
| 2 | Codex | 0 / 1 / 0 | one hidden call per command passes the check; quote and runs not in the evidence |
| 2 | GLM 5.3 | 0 / 0 / 1 | the same per-call gap |
| 2 | fresh-eyes | 2 / 2 / 5 | the quote is not in the cited file; no `preview` run without the agent variable; the re-read note cannot fire on a Dependabot bump; more Wrangler commands outside `deploy.sh`; wording |
| 3 | Codex | 1 / 2 / 0 | the new scripts are missing from three toolkit lists, so `make check` fails; a call set to `false` passes; the check proves a version match, not a re-read |
| 3 | GLM 5.3 | 0 / 2 / 3 | the same `false` gap; the agent-detection claim beyond its excerpt; "stops until read again"; no terminal in the no-agent capture; no artifact for the check's mutation run |
| 3 | fresh-eyes | 3 / 1 / 3 | the three missing list entries; a site's own Dependabot moves its pin with no check; the agent-detection claim; the `false` gap; the workflow header |
| 4 | Codex | 1 / 0 / 1 | a value containing `(banner hidden: true)` passes the check; two CI step names still say "re-read" |
| 4 | GLM 5.3 | 0 / 1 / 2 | `deploy.sh`'s header still says the toolkit re-reads the list; plan and test-header wording behind the fixes |
| 5 | Codex | 1 / 0 / 0 | a value holding a newline still passes the check |
| 5 | GLM 5.3 | 0 / 1 / 1 | the same newline case; the plan's case list leaves out M5 |
| 6 | Codex | 0 / 1 / 0 | a second call whose output goes to `/dev/null` is not seen by the check |
| 6 | GLM 5.3 | 0 / 1 / 0 | the same: the check reads only the run's captured output |
| 7 | Codex | 1 / 0 / 0 | the stand-in's `echo` cuts its line short at a `\c` in the arguments, losing the `no` |
| 7 | GLM 5.3 | 0 / 1 / 2 | a call that reaches Wrangler outside `node_modules/.bin` is not seen; missing-file noise on failure; the evidence file's header |
| 8 | Codex | 0 / 0 / 1 | `grep` still names a missing file when no call was made |
| 8 | GLM 5.3 | 0 / 0 / 0 | No BUG/RISK/NIT findings (one note on unchanged code: the stand-in could write through a symlink to the site's own wrangler; the linking loop skips `wrangler`, so it cannot) |

Tokens and time: round 1 Codex 66,480 (133 s), GLM 20,923 (116 s), fresh-eyes 135,863 (196 s;
logged without its token figure, which arrived after the log line). Round 2 Codex 51,297 (88 s),
GLM 21,389 (89 s), fresh-eyes 139,992 (188 s). Round 3 Codex 63,614 (118 s), GLM 46,635 (237 s),
fresh-eyes 141,554 (185 s). Round 4 (no fresh-eyes at High past round 3) Codex 71,994 (141 s),
GLM 27,499 (85 s). Round 5 Codex 50,530 (92 s), GLM 28,069 (122 s). Round 6 Codex 43,416 (88 s), GLM 28,598 (118 s). Round 7 Codex 50,123 (121 s), GLM 34,403 (144 s). Round 8 Codex 44,376 (123 s), GLM 28,975 (141 s).
Gate total: 19 seat runs, 959,867 tokens logged (fresh-eyes rounds 2 and 3 included; round 1 was logged with no token figure), plus round 1 fresh-eyes 135,863: 1,095,730 in all.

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
| F2-01 | RISK | Codex, GLM | one call per command printing `true` passes even if another prints `no` | fixed: no call may print `no`; a second, unhidden `wrangler whoami` now fails the test (`check-deploy-mutations.txt`, M3) |
| F2-02 | BUG | fresh-eyes | the quoted release-note words are not in the cited file | fixed: `wrangler-cf-release-notes.txt` holds both entries in full |
| F2-03 | BUG | fresh-eyes | no `preview` run without the agent variable | fixed: added to the preview capture; no warning there |
| F2-04 | RISK | fresh-eyes | the header's re-read note cannot fire: a Dependabot bump touches only `package.json` and the lockfile | fixed: `scripts/check_wrangler_banner.sh` fails when the pin differs from the header's "Read in Wrangler X.Y.Z", in `make check` and CI; `scripts/test_wrangler_banner.sh` pins it |
| F2-05 | RISK | fresh-eyes | more Wrangler commands run outside `deploy.sh` (`whoami`, `pages dev`, `pages project create`, `deployment list`, `deploy --config`) | fixed in the claim: Not covered and the BUGLOG row point to `docs/WHAT-THE-SKILLS-RUN.md` and name the main ones; which print the banner was not captured |
| F2-06 | NIT | fresh-eyes | the BUGLOG row still said the banner tells the AI to install a CLI | fixed: "suggests" |
| F2-07 | NIT | fresh-eyes | the header's list left out the active-profile line | fixed |
| F2-08 | NIT | fresh-eyes | "since 4.173": 4.173.0 still showed it once per session | fixed: "since 4.173.1" |
| F2-09 | NIT | fresh-eyes | "yellow": the captures carry no colour | fixed |
| F2-10 | NIT | fresh-eyes | `run()`'s comment did not name the new variable | fixed |
| F2-11 | BUG | host | the plan said `detectAgent()` reads the process's ancestry; its call passes an empty ancestry | fixed: the plan gives the real reason for the variable over clearing agent variables (`wrangler-4.173.1-cli-excerpts.txt`) |
| F3-01 | BUG | Codex, fresh-eyes | the two new scripts are in none of `check_cdpath_safe.sh`'s, `test_mktemp_guard.sh`'s or `package.sh`'s lists, so `make check` fails (the session's earlier run of those checks passed only because the scripts were not yet tracked) | fixed: added to all three |
| F3-02 | RISK | Codex, GLM, fresh-eyes | a second call with `WRANGLER_HIDE_BANNER=false` passes the check | fixed: any value but `true` fails (`check-deploy-mutations.txt`, M4) |
| F3-03 | RISK | Codex; NIT GLM | version equality does not show the list was re-read | fixed in the claim: the plan, the script's header and its success message say it checks the version line; the re-read is a person's step its failure message names |
| F3-04 | RISK | GLM; NIT fresh-eyes | "`detectAgent()` reads only environment variables" goes beyond the excerpt (`checkProcesses` and custom detectors not shown) | fixed: claim dropped; the reason kept is that the detection list is Wrangler's own and the variable is the switch the warning names |
| F3-05 | RISK | fresh-eyes | a site's own Dependabot moves its Wrangler pin with no re-read | fixed in the claim: `deploy.sh`'s header and Not covered say a site's own bump is not checked |
| F3-06 | NIT | GLM | the no-agent capture also had no terminal | fixed: the claim is scoped to non-interactive runs, and names the shorter note a terminal gets |
| F3-07 | NIT | GLM | no artifact for the check's mutation run | fixed: `check-wrangler-banner-mutation.txt` |
| F3-08 | NIT | fresh-eyes | the workflow's header list does not name the new job | fixed |
| F3-09 | BUG | host (`make check`) | F3-02's first fix piped `grep` into `grep -vq` under `pipefail`: an early exit could turn a failure into a pass, and `check_pipefail_pipes.sh` refused it | fixed: one `awk` reads each log whole (commit 2281b9c8); `make check` passes |
| F3-10 | BUG | host (`make check`) | the plan named the site's private repository; `check_clean.sh` refused it | fixed: names the site only |
| F4-01 | BUG | Codex | "any value but `true` fails" is wrong for a value such as `true)false`, which contains the passing text | fixed: the check compares the printed value exactly (M5) |
| F4-02 | RISK | GLM | `deploy.sh`'s header said the toolkit re-reads the list | fixed: it says the check fails until the line names the new version |
| F4-03 | NIT | Codex | CI step names said "re-read" | fixed |
| F4-04 | NIT | GLM | the plan still described the old predicate and left out M4 | fixed |
| F4-05 | NIT | GLM | `test_wrangler_banner.sh`'s header credited the check with the re-read | fixed |
| F5-01 | BUG | Codex; RISK GLM | a value such as `false`, a newline and `x` prints a line the check does not read, so it passes | fixed: the stand-in compares the variable with `true` itself and prints only `true` or `no`, so no value reaches the check in another shape (M6) |
| F5-02 | NIT | GLM | the plan's case list leaves out M5 | fixed: M4 to M6 named |
| F6-01 | RISK | Codex, GLM | a Wrangler call whose output is sent to `/dev/null` escapes the check, which read only the run's output | fixed: the stand-in also appends each call to `wrangler-calls.log`, which the check reads (M7) |
| F7-01 | BUG | Codex | `echo` in the stand-in reads `\c` in a call's arguments and stops, so the `no` marker is lost | fixed: `printf` with `%s` prints the arguments as they are (M8) |
| F7-02 | RISK | GLM | the check sees only calls through `node_modules/.bin` | fixed in the claim: the check's comment and the plan's Not covered say so. The round-7 request told the reviewers this was already in Not covered; it was not, and was added only in this fix |
| F7-03 | NIT | GLM | the failure output names a missing file when no call was made | fixed |
| F7-04 | NIT | GLM | the evidence file's header undercounts what it keeps | fixed |
| F8-01 | NIT | Codex | `grep` reports a missing `wrangler-calls.log` when `deploy.sh` makes no call | fixed: the file is emptied, not removed, before each run |

**Gate closed after round 8: no BUG or RISK open.** Red team not run: the change sets one display variable on the owner's own Wrangler calls; it touches no login, permission, data or deletion. The Wrangler bump replaces Wrangler's code, its login included, though its changes list nothing about login; that change is Cloudflare's, not ours, and a red team of this plan could only reread the changes the review already read (`wrangler-4.171-to-4.173.1-changes.txt`). A judgment, for the maintainer to overrule.
