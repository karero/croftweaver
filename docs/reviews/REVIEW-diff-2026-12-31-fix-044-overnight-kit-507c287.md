# DIFF review — `fix/044-overnight-kit` — four small 0.44 fixes

Base `771cc663` · head reviewed `f7424643` · depth: High (the coverage check decides what a file list holds, and item 2 touched what a script may write) · verdict: CLEAN · authority used: WORKTREE-WRITE, BRANCH-COMMIT and POST AUTHORITY — atom A: this session created the worktree, the branch and the pull request; GATED-THIS-DIFF for (9a49d630, 7772fc7f)

The brief had five items. Item 2 (`copy-skills.sh` refusing more linked folders) was built, reviewed twice and taken out: round 2 found another spelling past it, and the manager's rule set before that round was that this takes it out. Its BUGLOG row stays open.

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 507c2870 | full, base 771cc663 | codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only (first run failed on a bad byte in the evidence, rerun) · GLM 5.3 on melious (no usable final-review marker, counted) · fresh-eyes claude-sonnet-5-6, high | codex 167, 93,160 · GLM 192, 41,894 · fresh-eyes 238, 212,556 | 3/2/7 |
| 2 | 0f01b7ff | delta since 507c2870 | the same three | codex 112, 55,639 · GLM 145, 25,156 · fresh-eyes 213, 137,208 | 2/1/3, and 2 outside scope |
| 3 | 0d44ef92 | delta since 0f01b7ff | the same three | codex 108, 40,681 · GLM 105, 17,633 · fresh-eyes 107, 144,865 | 0/0/1 |
| final full read | 0d44ef92 | full | claude-opus-5-6, high | 235, 193,396 | 0/3/1 |
| 4 (earned: test-isolation; manager's yes) | 073a8b3d | delta since 0d44ef92 | codex and GLM | codex 94, 43,393 · GLM 79, 18,199 | 1/0/1 |
| wording pass | dabfebfc | delta since 073a8b3d (two log rows) | codex | 77, 42,195 | 1/0/0 |
| confirmation | 293e76e7 | delta since dabfebfc | codex | 71, 24,087 | 1/0/0 |
| second confirmation | f7424643 | delta since 293e76e7 | codex | 38, 22,478 | 0/0/0 |
| merge of main (PR 718) | 7772fc7f | merge link since f7424643 (one log row) | codex | 40, 27,166 | 0/0/0 |

4 rounds, a final full read and a wording pass; 29 findings; 1,139,706 reviewer tokens (the failed Codex run gave no figure).

| id | Sev | Source | Round | Finding | Status |
|---|---|---|---|---|---|
| 1 | BUG | codex | 1 | `.claude/./skills` slipped past the linked-parent check | gone with item 2 |
| 2 | BUG | codex | 1 | An ignored file with `"` or `\` in its name still failed the coverage check | fixed (NUL-separated), round 2 confirmed |
| 3 | BUG | fresh-eyes | 1 | README still said two folders never reach a site | fixed, then 13 |
| 4 | RISK | GLM | 1 | The parent check could not fire for a bare folder name | gone with item 2 |
| 5 | RISK | GLM | 1 | "Nothing in those skills reads from their tests" rested on a tripwire | refuted: grep of every shipped file of the three skills |
| 6-12 | NIT | fresh-eyes, GLM | 1 | Headers silent on ignored files; usage wording; `find` failure message; dot patterns; `website-motion` not in the test loop; `.md` files skipped; test fails without git | headers fixed; the usage, message and pattern ones gone with item 2; the loop left (its checks do not fit that skill's layout); `.md` and git refuted |
| 13 | BUG | codex | 2 | README claimed no toolkit test folder reaches a site; an opt-in skill copied by hand brings its own | fixed, round 3 confirmed |
| 14 | BUG | fresh-eyes | 2 | `.claude/../.claude/skills` with a linked `.claude` installed through the link | deferred under the manager's stop rule: item 2 is out; origin/main has the same gap (reproduced, also with `.claude/skills`); open BUGLOG row |
| 15-18 | RISK, NIT | GLM, fresh-eyes | 2 | `rc` after the NUL pipeline; failing `cd`; `rmdir`; alignment | `rc` refuted (`pipefail`, measured 128); the rest gone with item 2 |
| 19-20 | RISK | GLM, outside scope | 2 | Line break in a file name; failing `mktemp` | BUGLOG row (rare, fails loudly); refuted (`set -e`) |
| 21 | NIT | fresh-eyes | 3 | The link row was wrong about where skills land through `.claude/..` | fixed, then 27 |
| 22 | RISK | final read | | The new coverage test wrote into the caller's git index when `GIT_DIR` was set | fixed: it unsets `GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE`; index went 1 → 85 before, stays 1 after; round 4 confirmed |
| 23 | RISK | final read | | Playwright's UI mode counts every project as selected | re-sorted: rare; comment and open BUGLOG row |
| 24 | RISK | final read | | The link count misses single-quoted and unquoted `href`; SKILL.md said a count of 0 means the site links only to itself | SKILL.md reworded; open BUGLOG row for the reader |
| 25 | NIT | final read | | Test comments still spoke of two folders | fixed |
| 26 | BUG | codex | 4 | The UI-mode row said the Chromium project must come after another | fixed, wording pass confirmed |
| 27 | NIT | GLM | 4 | The link row contradicted itself about where skills land | fixed, then 28 |
| 28 | BUG | codex | wording pass | The row said the skills land outside the site | fixed, then 29 |
| 29 | BUG | codex | confirmation | The row said `.claude/..` never lands inside the link's target | fixed: it says how the path resolves (measured for both kinds of target); second confirmation clean |

No automated test holds the `GIT_DIR` unset; it was measured by hand, both ways. The older test scripts that run git without it have an open BUGLOG row. Playwright's UI mode was read in its code, not run.

Waivers and deferrals: none signed by the owner. Finding 14 is deferred under the manager's rule, because the code it is about left this change; the owner has not been asked. Reproduced on the merge-base 771cc663, with `site/.claude` a link to `dot/claude`, run in `site/`:

```
$ copy-skills.sh .claude/../.claude/skills
all 29 skills asked for are in .claude/../.claude/skills
exit 0
website-qa landed in dot/.claude: yes
$ copy-skills.sh .claude/skills
all 29 skills asked for are in .claude/skills
```

Notes: round 4 ran on the test-isolation kind (finding 22). The wording pass and both confirmations cover `docs/BUGLOG.md` table rows only, which is prose; Codex's chain is unbroken from round 1 to 7772fc7f. After the merge of main the only change in this branch's own files is `docs/BUGLOG.md`: the coverage-check row main brought, closed here, and a second copy of the link-check row removed.
