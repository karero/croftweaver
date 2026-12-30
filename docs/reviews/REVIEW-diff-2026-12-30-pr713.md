# DIFF review — PR 713 — link audits, page check and team setup no longer miss or mislead

Base `8c7be33e` (main `04d439ae` merged in later) · depth: High (deletion and branch protection are in the ruleset blocks) · verdict: CLEAN · authority used: post, commit — this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 0d7670ab | full | codex gpt-6.1-sol, config effort · melious glm-5.3 · fresh-eyes claude-sonnet-5-6 | 164 s, 82,530 · 248 s, 66,390 · 308 s, 194,603 | 1/4/8 |
| 2 | e517dd53 | delta | the same three | 171 s, 70,169 · 188 s, 33,738 · 403 s, 175,194 | 0/4/5 |
| 3 | 4d31e744 | delta | codex · melious; fresh-eyes not run (no BUG in round 2) | 118 s, 45,447 · 163 s, 19,519 | 1/0/3 |
| 4 | 7eb548ff | delta | codex · melious | 85 s, 35,261 · 60 s, 11,263 | 0/1/0 |
| final full read | 7eb548ff | whole change | claude-opus-5-6 | 354 s, 210,582 | 0/2/4 |
| 5 | 3f957cc3 | delta, with the 715 head merged | codex alone (manager's choice) | 238 s, 83,079 | 0/1/0 |
| check of the removal | d040e2f8 | delta | codex | 95 s, 51,692 | 1/0/0 |
| check of that fix | 5712f9dd | delta | codex | 24 s, 20,571 | 0/0/0 |
| wording pass | e5a25ac1 | this record | codex | 111 s, 56,419 | 1/0/0 (the record called H2 fixed) |

Codex ran as codex-cli 0.180.0, read-only. Total through the wording pass: 1,156,457 tokens. The confirmation of its fix is in the PR comment.

| id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1 | BUG | codex, fresh-eyes | `href=` inside another attribute's value was taken as the link | fixed, then removed with the wider pattern (L1) |
| F2 | RISK | codex | The ruleset count read one page | fixed (`per_page=100`) |
| F3 | RISK | codex | website-qa said the browser install is once per machine | fixed |
| F4 | RISK | fresh-eyes | The two-hosts message advised a comment that `ship.sh` counts | fixed |
| F5 | RISK | melious | `ship.sh` and `deploy.sh` still read commented `site:` lines | refuted: not one of the row's gaps; `ship.sh` says it cannot verify on two hosts |
| F6–F13 | NIT | melious, fresh-eyes | Hint headings, a test helper, fixture provenance, release row, setup messages, early link count, SETUP.md pointers, the stand-in `gh` | F8 refuted; F12 a BUGLOG row; the rest fixed |
| H1 | RISK | codex | More than 100 rulesets defeats the count | follow-up, BUGLOG row (rare) |
| H2 | RISK | fresh-eyes | No test for a valueless attribute before `href` | test added, then removed with the wider pattern (L1) |
| H3 | RISK | fresh-eyes | One "once per machine" left in SETUP.md | fixed |
| H9 | RISK | fresh-eyes | A third copy of the old link count in `new-website/SKILL.md` | follow-up, BUGLOG row |
| H4–H8 | NIT | several | Read-backs, test messages, jq in the stand-in, a block-commented `site:`, release row | H7 refuted (shown wrong by J1); the rest fixed |
| J1 | BUG | codex | The audit skill's early count could read an old `site:` and skip the audit | fixed by cutting the early count |
| J2 | NIT | melious | A test case on the valueless attributes | fixed, then removed with L1 |
| J3, J4 | NIT | melious | BUGLOG row wording | fixed |
| R4 | RISK | melious | "The report's first line counts the links" unsupported | refuted: a run prints that line first |
| K1 | RISK | final read | A stray quote before `href` hid a link main finds | fixed, then removed with the wider pattern (L1) |
| K2 | RISK | final read | Pasted into interactive zsh, the first ruleset block ran nothing (older than this PR) | fixed; reproduced with a real paste before and after |
| K3–K6 | NIT | final read | A comment too broad, spaces and capitals in `<a>` tags, a lost extraction pointer, the "(FAQ)" ending in the page template | K4 is part of the reopened row; the rest fixed |
| L1 | RISK | codex | `<a =foo href="…">`: main finds the link, the wider pattern did not | the manager's stop rule: single- and unquoted-`href` support removed, main's pattern restored, the BUGLOG row open for that part |
| L2 | BUG | codex | The Makefile still promised "every quoting of a link" | fixed |

Kinds past round 3: round 4 `audit-snippet-site-host` (the early count was cut, J1); round 5 `link-pattern,ruleset-paste`. The link pattern was cut after round 5.

Follow-ups, each a BUGLOG row: link quoting and letter case (the 2026-11-21 row, reopened), more than 100 rulesets, the third link count, three SETUP.md pointers in website-team-setup.
Not checked: no sign-in to Cloudflare, so the token page's labels rest on the 2026-11-17 look; what GitHub answers to a second ruleset of the same name.
