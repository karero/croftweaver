# DIFF review — feat/044-copy-skills-script — a script copies a new site's skills and checks that they all arrived

Base `b586acc2` · depth: High (the script deletes folders inside a new site) · verdict: CLEAN (A4 closed by a test) · authority used: post, commit — this session creates the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 7ef33b94 | full | codex gpt-6.1-sol, config effort · melious glm-5.3 · fresh-eyes claude-sonnet-5-6 | 195 s, 87,726 · 299 s, 66,995 · 170 s, 242,342 | 1/1/5 |
| 2 | d7e97c4a | delta since 7ef33b94 | the same three | 115 s, 48,259 · 148 s, 18,814 · 98 s, 136,190 | 1/1/2 |
| 3 | cadd0fd1 | delta since d7e97c4a | the same three | 79 s, 34,973 · 85 s, 12,754 · 81 s, 108,166 | 0/1/2 |
| final full read | 137173d5 | whole change | codex · melious (manager's choice; it replaces a round 4 for 3f73cb02) | 124 s, 84,260 · 245 s, 60,150 | 0/1/2 |
| wording pass, then its confirmation | 119a013c…e7ab174e | this record and two lines of prose | codex, medium | 97 s, 37,398 · 56 s, 27,787 | 0/1/0 (row T3, corrected) |
| merge of PR 716 | 7fcb5500 | the merge, in the files this change touches | codex alone | 117 s, 61,462 | nothing new |

Codex ran as codex-cli 0.180.0, read-only. Gate 20261230T211952Z-75072.

| id | Sev | Source | Round | Finding | Status |
|---|---|---|---|---|---|
| A1 | BUG | fresh-eyes | 1 | SKILL.md and two comments said all toolkit tests stay behind | fixed |
| A2, A3 | NIT | fresh-eyes | 1 | Punctuation; the `cp` block's check caught any link, the script only its own names | fixed |
| A4 | RISK | melious | 1 | No run shows Antigravity runs the script while the release test denies `rm` | closed by a test after the reviews, as the maintainer chose (below) |
| A5–A7 | NIT | melious | 1 | The trap before `mktemp`; a failed `rm` without a message; "cp" in two test docs | refuted: `mktemp` comes first; `set -e` stops with `rm`'s own message; SKILL.md still copies the templates with `cp` |
| R1 | BUG | codex, the other two as NIT | 2 | A link whose name starts with two dots passed | fixed |
| R2 | NIT | fresh-eyes | 2 | The skills folder itself being a link passed | fixed |
| R3 | RISK | melious | 2 | Copies might keep internal links | refuted: the script uses `cp -RL`; no tracked link under `skills/` |
| R4 | NIT | melious | 2 | A skill already there is not searched for links | follow-up, BUGLOG row |
| S1 | RISK | codex, the other two as NIT | 3 | A linked skills folder given with `/` at the end passed | fixed (3f73cb02): refused before anything is copied |
| S2, S3 | NIT | fresh-eyes, melious | 3 | A linked folder was refused only after the copy; a linked parent passes | S2 fixed with S1; S3 in the BUGLOG row |
| T1 | RISK | melious | final read | A linked folder spelled `skills/.` still passes | follow-up, BUGLOG row (manager's stop rule: rare; new folders are added where the link points, nothing there is changed or deleted). Run: `…/skills/.` exit 0, 29 folders added where the link points; a space at the end exit 0, nothing added there, a new folder `skills ` in the site, so that claim is refuted |
| T2 | NIT | melious | final read | A test comment said a half-way copy leaves no skill behind | fixed |
| T3 | NIT | melious | final read | The trap would not run on a stop signal | refuted for a script file, which is how SKILL.md runs it: under `/bin/bash` 3.2, TERM ran the EXIT trap while a child ran, between commands and in a loop, and the temporary folder went. A `bash -c` one-liner ending in the signal skips it |

S1: with `copy-skills.sh` as round 3 reviewed it, the shell test fails `linked skills folder: says so`, `linked skills folder: nothing is written through it`, `folder with a slash at the end: refused` and `folder with a slash at the end: nothing is written`.

A4, the test (2026-12-30): Antigravity 1.6.5 (gemini-4-hydrogen-high) was asked to run the copy command of `new-website` §3 step 3 at 7fcb5500, under the release test's session settings, which deny `rm`. `copy-skills.sh` exited 0 and reported all 29 skills; all 29 matched that commit and no `.copy.*` folder was left. A plain `rm` in the same run was refused by the deny rule. This covers the always-on skills on that Antigravity version only: no optional skill, no scaffold, build or site tests.

Notes: no round 4 (manager); the final read covered 3f73cb02.
