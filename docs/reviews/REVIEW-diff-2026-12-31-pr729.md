# DIFF review — PR 729 — no other page can frame Keystatic's admin in the browser
Base `61666b1b743c2dbbe60de52d554488dd6219e9fd` (rounds 1 and 2: `4aa5a3aa`, main merged after round 2) · depth: High (the change sits in front of a login) · verdict: **PASS, no BUG or RISK open** · authority used: POST, WORKTREE-WRITE, BRANCH-COMMIT — atom A, this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers: version, model, effort, sandbox | seconds, tokens per seat | BUG/RISK/NIT (merged) |
|---|---|---|---|---|---|
| 1 | `0e84cad0` | full diff from `4aa5a3aa` without `docs/reviews/`, with evidence | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only · glm-5.3, HTTP API, text only · fresh-eyes claude-sonnet-5-6 subagent | 168 s, 52,902 · 290 s, 29,664 · 203 s, 176,181 | 0/4/8 |
| 2 | `1aaa9d39` | delta since `0e84cad0` (`base:` 0e84cad0), with evidence and the round 1 record | codex and glm, as above | 89 s, 40,514 · 384 s, 26,513 | 0/0/2 |
| merge link | `4be06f8d` | `merge_link.sh` delta since `1aaa9d39` with the starter's `package.json` (`base:` 1aaa9d39), with evidence and the earlier findings | codex and glm, as above | 187 s, 108,954 · 237 s, 45,769 | 0/1/3 |

| id | Sev | Source | Round | Finding — one line | Status | Evidence |
|---|---|---|---|---|---|---|
| R1-F1 | RISK | codex | 1 | The claim that the site's policy stops the admin had no record | refuted | the plan's browser run quotes the console: api.github.com and the font stylesheet blocked |
| R1-F2 | RISK | codex | 1 | "A site middleware's policy stays in force" had no browser proof | refuted | Chromium 161: a site's `script-src 'none'` still blocks scripts after the wrapper appends its own (two CSP headers, 2 violations) |
| R1-F3 | RISK | glm | 1 | The match also covers a site's own pages below `/keystatic` | follow-up (re-sorted: rare) | the rule only forbids more; open `docs/BUGLOG.md` row |
| R1-F4 | RISK | fresh-eyes | 1 | The check of another integration's early answer passed when that middleware never ran | fixed, externally reverified | `1aaa9d39`; without the middleware the address answers 200 with the admin, so the body comparison fails |
| R1-F5 | NIT | codex | 1 | No same-origin framing parent | refuted | the header check compares the whole lines `DENY` and `frame-ancestors 'none'`, so `'self'` fails |
| R1-F6 | NIT | glm | 1 | The moved-route loop left empty folders | fixed, externally reverified | `1aaa9d39` |
| R1-F7 | NIT | glm | 1 | `page.route` in the picker looks like a no-op | refuted | the context route aborts every other origin; the page route lets the framing page load |
| R1-F8 | NIT | glm | 1 | `chrome-error` could come from any failure | refuted | the same run drives the admin top level first, and both checks fail with the old wrapper |
| R1-F9 | NIT | glm | 1 | Vite plugin and integration share a name | refuted | two separate lists; nothing looks the name up |
| R1-F10 | NIT | fresh-eyes | 1 | A BUGLOG row says "fixed" and "stays open" | refuted | the plan decides both rests stay out and asks for the row to name them |
| R1-F11 | NIT | fresh-eyes | 1 | `routePattern` is read before `next()` | refuted | the plan's run: `next('/keystatic')` from another address shows "Not found" |
| R1-F12 | NIT | fresh-eyes | 1 | BUGLOG release-notes row: which sites it means | fixed, externally reverified | `1aaa9d39` |
| R2-F1 | NIT | glm | 2 | No record of a passing run of the script as it then was | refuted | that run was made on `1aaa9d39` and passed |
| R2-F2 | NIT | glm | 2 | BUGLOG "starts with" overstates the match | fixed, externally reverified | `4be06f8d` |
| M-F1 | RISK | glm | link | A row from main says the starter has listed `node-html-parser` since its first release | refuted | `git show v0.1:skills/new-website/templates/astro/package.json` lists `^8.0.4` |
| M-F2 | NIT | glm | link | A row from main lost its "not tried against Google" caveat | follow-up | text that came in with main |
| M-F3 | NIT | glm | link | `2>/dev/null` could hide a git that lists no variables to unset | follow-up | a line that came in with main |
| M-F4 | NIT | glm | link | A row from main does not name `test_keystatic_github.sh` | follow-up | text that came in with main |

Follow-ups: M-F2, M-F3 and M-F4, all on what main already holds.
Notes: run on `4be06f8d`: `bash scripts/test_keystatic_github.sh` and `make check`, both exit 0; with the old wrapper the test failed 13 new checks (before round 1).
Fresh-eyes ran in round 1 only (no BUG there, so none owed later).
UNVERIFIABLE entries in the merge link are about text from main and the plan's earlier records; confirmed as findings: 0.
