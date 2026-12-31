# DIFF review — PR 724 — a start for owners who already have a website
Base `8b5b46a410d05d788e2e792bc17bba96b74b3405` · depth: High (deploy text; tells owners when a paid plan may be cancelled) · verdict: **PASS, no BUG or RISK open** · authority used: POST, WORKTREE-WRITE and BRANCH-COMMIT AUTHORITY — atom A (this session created PR 724 and commits to its own worktree and branch)

The build brief stops at round 3. Rounds 4 to 6 ran on the manager's later message asking that the unread fixes be read before the push.

| Round | Head | Artifact | Reviewers: version, model, effort, sandbox | seconds, tokens per seat | BUG/RISK/NIT (merged) |
|---|---|---|---|---|---|
| 1 | `4c1208e1` | full diff from base `8b5b46a4` without `docs/reviews/`, with evidence | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only · GLM 5.3 on melious, text only · fresh-eyes claude-sonnet-5-6, read-only by instruction | 127 s, 88,514 · 230 s, 56,628 · 240 s, 249,207 | 4/5/8 |
| 2 | `1bea1702` | delta since `4c1208e1`, with evidence and the round 1 record | the same three | 183 s, 83,356 · 240 s, 51,288 · 166 s, 178,318 | 4/1/4 |
| 3 | `14a71ed8` | delta since `1bea1702`, with evidence and the round 2 record | the same three | 138 s, 72,861 · 186 s, 38,384 · 122 s, 163,044 | 1/4/4 |
| 4 | `fb795872` | delta since `14a71ed8`, with evidence and the round 3 record | Codex and GLM, as above (no fresh-eyes past round 3) | 99 s, 69,374 · 260 s, 42,439 | 0/0/2 |
| Final full read | `fb795872` | the whole change at that head | a fresh claude-opus-5-6 subagent | 195 s, 230,880 | 1/2/3 |
| 5 | `dd70611f` | delta since `fb795872`, with evidence and the findings so far | Codex and GLM | 117 s, 69,325 · 156 s, 34,079 | 0/1/1 |
| 6 | `a3c15ec4` | delta since `dd70611f`, same | Codex and GLM | 63 s, 46,896 · 135 s, 30,822 | 0/0/2 |

Total: 6 rounds and the full read, 16 seat runs, 1,505,415 tokens. The plan's round 4 fixes, unread until then, were in round 1's diff and its brief said so.

Wording pass: one Codex pass over everything after `a3c15ec4` reported that it holds a line of the fenced move-record template, which a wording pass may not cover. So Codex and GLM read everything after `a3c15ec4` again at full scope, this file included. Both results are in the PR comment. The re-read found no BUG in the shipped text; its findings are the G rows below, and one Codex confirmation read the fixes to this record. The wording pass and the re-read added 3 seat runs, 165,223 tokens.

Checks (`make check`, `make test-wordpress-inventory`, `bash scripts/check_buglog_rows.sh`) run on the pushed head; their results are in the PR comment.

| id | Sev | Source | Round | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| D1-01 | BUG | fresh-eyes | 1 | Seven days could count from the nameserver change | fixed, externally reverified (round 2; its remainder is D2-01) | `9b92e535` |
| D1-02 | BUG | fresh-eyes | 1 | Old-site folder missing from the list of writes outside the site folder | fixed, externally reverified | `9b92e535` |
| D1-03 | BUG | fresh-eyes | 1 | "would report no finding" wrong where pages moved | fixed, externally reverified | `9b92e535` |
| D1-04 | BUG | codex | 1 | The move record points at a skill that is not copied into the site | **refuted** (round 2 codex verified), one guard line added | The plan decides it; steps 3 to 9 need the old-site folder, on the owner's computer where the toolkit is |
| D1-05, D2-05 | RISK | codex | 1, 2 | Wildcard-last rule rests on an unreproduced measurement | refuted (round 3 codex: support gap closed) | Local Wrangler 4.177.0: wildcard first 100 of 151, last 151 of 151; runner in the round 3 evidence. Not run on a deployed site |
| D1-06 | RISK | melious | 1 | Step 7 did not say which list gets new rows | fixed, externally reverified | `9b92e535` |
| D1-07, D2-03 | BUG | melious, codex | 1, 2 | wordpress-inspector description over 900 characters | fixed, externally reverified | round 1 raised it as a RISK and refuted it, round 2 as a BUG: 901 as YAML parses it; now 899 (`14a71ed8`) |
| D1-08 | RISK | melious | 1 | A text file in place of `urls.csv` unsupported | refuted (rounds 2 and 3 verified) | `check_move.read_addresses` reads a plain list |
| D1-09 | RISK | fresh-eyes | 1 | Mail check garbled; missed a CNAME mail name and a `www.` site | fixed, externally reverified | `9b92e535`, `1bea1702` |
| D1-10 to D1-17 | NIT | melious, fresh-eyes | 1 | Wording, BUGLOG row wording, PowerShell, record lines, trigger phrase | fixed | `9b92e535` |
| D2-01 | BUG | codex, fresh-eyes | 2 | First deploy still sent to the setup script, which needs an active zone | fixed, externally reverified | `14a71ed8`; `cloudflare-setup.mjs:645` |
| D2-02 | BUG | fresh-eyes | 2 | New-domain branch took back the keep-paying warning too | fixed, externally reverified | `14a71ed8` |
| D2-04 | BUG | codex, fresh-eyes | 2 | A hand-made list has no `inventory.json`, which the launch check reads first | fixed, externally reverified | `14a71ed8` |
| D2-06 to D2-09 | NIT | all | 2 | Second count's role, PowerShell, "ask the owner", one unwrapped line | fixed, externally reverified | `14a71ed8` |
| D3-01 | BUG | fresh-eyes, GLM | 3 | Step 8 said `deploy:live` gives the Preview link; it prints none | fixed, locally verified | `fb795872`; `deploy.sh:217`, `workers_dev: false` in `wrangler.jsonc` |
| D3-02 | RISK | codex | 3 | Whether a Preview link exists before the domain moves is unchecked | refuted on documentation, not run live | Step 8 now names `deploy:preview`. Cloudflare's Previews page: Previews are served on `workers.dev`, a custom domain, or both (`curl` of developers.cloudflare.com/workers/previews/index.md, 2026-12-31). Cloudflare's workers.dev page: disabling the `workers.dev` route does not disable Preview URLs (read 2026-12-31, developers.cloudflare.com/workers/configuration/routing/workers-dev/). A live test needs a deploy, which the brief excludes |
| D3-03 | RISK | fresh-eyes | 3 | Token steps ask for zone rows before the domain is on Cloudflare | fixed, locally verified | `fb795872`, paths (A) and (B) |
| D3-04 | RISK | fresh-eyes | 3 | New-domain branch could let the old plan go while it forwards the old addresses | fixed, locally verified | `fb795872` |
| D3-05 | RISK | GLM | 3 | A half-written count could pass for an owner's list | refuted | `wp_inventory.py` writes `inventory.json` first and `urls.csv` last; on exit 2 it writes nothing |
| D3-06 to D3-09 | NIT | fresh-eyes, GLM | 3 | Setup-script condition, unwrapped line, PowerShell exit code, which pages changed | fixed, locally verified | `fb795872` |
| R4-01 | NIT | GLM | 4 | The setup script's token steps ask for zone rows even for a domain not yet on Cloudflare | refuted (round 5 codex verified) | Item 1 sends such an owner to the script only after the nameservers change |
| R4-02 | NIT | GLM | 4 | Two lines wider than the file's wrap | fixed, externally reverified | `dd70611f` |
| F-01 | BUG | full read | — | The old-address check treats `www.` and the bare name as one, so all five cancel conditions could pass while one still served the old host | fixed, externally reverified (rounds 5 and 6) | `dd70611f`; `check_move.py` `_bare`. Not run against a live zone |
| F-02 | RISK | full read | — | Several address records at the host stop both launch paths after the old site is detached | fixed, externally reverified | `dd70611f`; `cloudflare-setup.mjs:1272` |
| F-03 | RISK | full read | — | The first-deploy guide's rollback note gave a weaker rule for retiring the old setup | fixed, externally reverified | `dd70611f` |
| F-04 to F-06 | NIT | full read | — | One stop message of the count covered; an end date asked for before the switch; private details into a public README | fixed, externally reverified | `dd70611f` |
| D5-01 | RISK | GLM | 5 | Several address records at the other name; the text proxied one | fixed by a cut, externally reverified (round 6) | `44b9d7b4` |
| D5-02 | NIT | GLM | 5 | "record" read as any type | fixed, externally reverified | `44b9d7b4` |
| D6-01 | NIT | GLM | 6 | One request reaches only one of several records | fixed, locally verified | `352eb4e3` |
| D6-02 | NIT | GLM | 6, outside scope | Condition 1 asked about the name's records now, so a record deleted at launch dropped the duty | fixed, locally verified | `352eb4e3`: keyed to the saved list |
| G-01 | RISK | codex | re-read | Wildcard-last order, a Preview with `workers_dev` off and forwarding with several records are not shown live | follow-up | Listed under "Not run" |
| G-02 | BUG | GLM | re-read | The round 1 tally reads 4/5/8 against five BUG rows | refuted | The tally is round 1's own: D1-07 was a RISK then; its row now says so |
| G-03 | RISK | GLM | re-read | The record cites no run of the checks | fixed | The line above the table |
| G-04 | RISK | GLM | re-read | The Previews page does not speak to `workers_dev: false` | refuted | The workers.dev page, quoted in D3-02 |
| G-05, G-06 | NIT | GLM | re-read | Round 6 tally; a blank line that broke the round table | fixed | |
| G-07 | NIT | GLM | re-read | The move-record copy of condition 1 does not repeat the dashboard check for several records | follow-up | Condition 1 asks that the name forwards, which a partly proxied name does not do for everyone |
| G-08 | NIT | GLM | re-read | "every one of them is proxied" could read as a fact, not a check | follow-up | |

Follow-ups: G-01, G-07, G-08, and the `a` mechanism in an SPF record, which can name the replaced address (BUGLOG row kept open).

Not run, so not shown by this review:
- No live domain, DNS or deploy: the forwarding at the other name, a Preview link on a Worker with no domain, and the order of unassigning at Wix or Squarespace are read from documentation only.
- The wildcard-last order on a deployed site (measured with local Wrangler only).
- PowerShell behaviour.
- The reviewers were not sent the cold-run transcripts; the results are in the PR description.

