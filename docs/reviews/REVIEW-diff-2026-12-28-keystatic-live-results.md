# DIFF review: Keystatic instructions corrected to the live test of 2026-12-28

Base `3426a923` · depth: High (the changed instructions cover branch protection, login and deploys) ·
verdict: CLEAN, follow-ups below · gate `20261228T141151Z-19279`.
Authority: the branch and worktree were created by this session, which also opens the pull request.

| Round | Head | Artifact | Seats | seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `9777cb62` | full | Codex gpt-6.1-sol (config effort, read-only) | 52, 36,243 | none |
| 1 | `9777cb62` | full | GLM 5.3 on melious | 109, 23,732 | 0/0/3 |
| 1 | `9777cb62` | full | fresh-eyes (Sonnet) | 147, 173,555 | 1/4/2 |
| 2 | `65361c3b` | delta since `9777cb62` | Codex · GLM · fresh-eyes | 35, 34,285 · 99, 23,113 · 56, 124,046 | 1 BUG (F8, all three), 4 NIT |
| 3 | `425025d5` | delta since `65361c3b` | Codex · GLM · fresh-eyes | 45, 29,435 · 70, 13,254 · 25, 106,365 | none |
| final read | `425025d5` | full | fresh-eyes (Opus) | 62, 138,010 | 0/1/4 |
| 4 | `2b9bfc3b` | delta since `425025d5` | Codex · GLM | 54, 32,305 · 65, 16,992 | 0/0/2 |
| wording pass | `4acd82d0` | delta since `2b9bfc3b` | Codex | 53, 26,236 | none |

Evidence sent every round: the live-test results note, with the test site's host, repository and app
names and a person's name replaced; package versions from the test site's lockfile; the template diff
between the tested commit and `main`. Rounds 2 and later added the log of a fresh clone without `.env`;
round 4 added the note's lines on what the test does not prove.

| id | Sev | Source | Round | Finding | Status |
|---|---|---|---|---|---|
| F1 | BUG | fresh-eyes | 1 | "the `edit/` branch stays until someone deletes it" ignored that `website-team-setup` §3 has GitHub delete merged branches | fixed in part, then F8 |
| F2 | RISK | fresh-eyes | 1 | the preview login's 500 was given a cause as fact; the note says likely, not checked | fixed |
| F3 | RISK | fresh-eyes, GLM | 1 | only saving was tried on a protected `main`, and the fallback for an error was gone | fixed |
| F4 | RISK | fresh-eyes | 1 | a two-stage owner is not told to stay off the live branch in the admin | follow-up: plan task 8, added to the two-stage row's "Left" list; the skill still says not to offer it there |
| F5 | RISK | fresh-eyes | 1 | nothing said a pull request must be opened | fixed |
| F6 | NIT | fresh-eyes | 1 | "a save is a commit that nobody reviewed" implied a protected save is reviewed | fixed |
| F7 | NIT | fresh-eyes | 1 | the adapter-layout row said single-stage only | fixed |
| G1 | NIT | GLM | 1 | the release-notes row's two-stage reason needed qualifying | fixed |
| G3 | NIT | GLM | 1 | the run without `.env` is in no supplied log | refuted: log sent from round 2 (117 passed, 2 skipped) |
| F8 | BUG | Codex, fresh-eyes, GLM (NIT) | 2 | F1's "until someone deletes them" was still there | fixed, re-verified in round 3 |
| F9 | NIT | fresh-eyes | 2 | "a save goes live without waiting for CI" is true of `main` only | fixed |
| F10 | NIT | fresh-eyes | 2 | "a locked `production`" means nothing in the skill | fixed |
| F11 | NIT | GLM | 2 | the release-notes row does not name the pull request | refuted: it says "until a pull request merges it" |
| F12 | NIT | GLM | 2 | the release-notes row leaves out the preview login's 500 | follow-up, logged |
| F13 | NIT | fresh-eyes | 2 | the two-stage paragraph gives an unchecked cause for the 2026-12-23 preview login's 500 | follow-up, logged |
| R1 | RISK | final read | - | the test repository was public and on a personal account, which the limits left out | fixed, re-verified in round 4 |
| N1 | NIT | final read | - | step 7's check assumed an unprotected `main` | fixed, re-verified in round 4 |
| N2 | NIT | final read | - | nothing said what to do with what stays after the merge | fixed for the branch; the preview half is H1 |
| N3 | NIT | final read | - | "The 2026-12-23 test" had lost its introduction | fixed, re-verified in round 4 |
| N4 | NIT | final read | - | a comment in `scripts/tests/fixtures/keystatic-github/picker.cjs` calls GitHub's refusal wording an assumption | follow-up, logged (this change edits no code) |
| H1 | NIT | GLM | 4 | the skill does not say what to do about the preview that stays | follow-up, logged: how to remove it was not tried |
| H2 | NIT | GLM | 4 | step 7 does not say the merge waits for the checks | fixed, checked by the wording pass |

UNVERIFIABLE entries: asked mainly for live records of GitHub, Cloudflare and Keystatic behaviour; none
was confirmed as a finding. The test site is deleted, so those claims rest on the results note.

Follow-ups: F4 (plan task 8); F12, F13, N4, H1 in one `docs/BUGLOG.md` row; `website-team-setup` §3b
still calls the "Restrict updates" rule "not yet tested on a real site": part of the lock
instructions, plan task 8.

Notes:
- Round 4 was earned by the final read's R1 (`test-limits`) and approved by the session manager.
- Logged tokens for the gate: 777,571 (13 seat runs), not counting the fixes or the host's own work.
