# PLAN review: three small guards for 0.44 (2026-12-30)

Plan: `SKILL-PLAN-kit-044-guards.md`. Normal depth; seats: Codex (gpt-6.1-sol) and GLM 5.3 (melious)
every round, fresh-eyes (a Sonnet subagent that did not write the plan) in round 1, then a final full
read by an Opus subagent new to the plan. Gate `20261230T145123Z-70500`. Verdict: CLEAN (no BUG or
RISK open).

| Round | Head | Reviewer | BUG / RISK / NIT | Tokens (seconds) |
|---|---|---|---|---|
| 1 | `0062efcd` | Codex | 4 / 2 / 0 | 70,140 (158) |
| 1 | `0062efcd` | GLM 5.3 | 1 / 4 / 2 | 32,228 (196) |
| 1 | `0062efcd` | fresh-eyes | 4 / 2 / 6 | 161,738 (257) |
| 2 | `72063a80` | Codex | 2 / 1 / 0 | 88,203 (238) |
| 2 | `72063a80` | GLM 5.3 | 0 / 1 / 3 | 38,474 (199) |
| 3 | `99d614fb` | Codex | 0 / 1 / 0 | 63,857 (104) |
| 3 | `99d614fb` | GLM 5.3 | 1 / 1 / 2 | 42,900 (242) |
| full read | `c93d0725` | Opus | 0 / 2 / 4 | 148,759 (249) |
| wording pass | `1af6c757` | Codex | 2 / 1 / 0 | 60,961 (102) |
| confirmation | `63023b6b` | Codex | 0 / 0 / 0 | 41,070 (46) |

Total logged: 748,330 tokens.

**What Codex and GLM have not seen in a full round:** the folder check on a site with Keystatic's
GitHub mode (P29) and the test case for a pinned skill (P32). The manager session decided that no
round 4 was needed: the build's own review sees the real lines.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| P1 | BUG | Codex, fresh-eyes | `test_mktemp_guard.sh` runs every script with no argument; the new one was not handled | fixed: listed in `EXEMPT` |
| P2 | BUG | fresh-eyes | `check_cdpath_safe.sh` fails on a script it does not know; it was not in the table | fixed: `NOT_RUN` |
| P3 | BUG | Codex, GLM, fresh-eyes | the browser check started Chromium on a site that tests with Firefox | fixed: it returns at once; run; a test added |
| P4 | BUG | Codex, fresh-eyes | `test_served_build.sh` runs without a browser, on purpose, and would stop | fixed: `globalSetup: undefined` there; run |
| P5 | BUG | Codex, GLM | the success line claimed to count all skills in the site | fixed: it counts those asked for |
| P6 | BUG | fresh-eyes | two browser tests sat in a CI step that runs before the browser is installed | fixed: a file of their own, after it |
| P7 | BUG | fresh-eyes | "nothing in CI runs a deploy" was false: `test_keystatic_github.sh` ends with a dry run of the plain starter | fixed: part 3 is the folder check only |
| P8 | RISK | fresh-eyes | the test for the left-behind folder would always pass once the list has two paths | fixed: one check per folder |
| P9 | RISK | Codex | "a launch cannot disagree with the tests" claimed too much | fixed: the first project only |
| P10 | RISK | Codex, GLM | the check of `website-motion`'s `.md` files finds two names only | fixed: the plan says so |
| P11 | RISK | GLM | three excludes for a list of two | refuted: three git calls that each name the one path |
| P12 | RISK | GLM | no proof that a Wrangler update runs `template-tests`, or that its check is required | refuted: the path filter and the branch rules |
| P13–P19 | NIT | GLM, fresh-eyes | wording, and files missing from the table | P17 answered (one shared loop); the others fixed |
| P20 | BUG | Codex | a retry keeps an old `website-motion` with its tests, against scenario 1.5 | fixed: the scenario covers what the script copies or a refresh replaces |
| P21 | BUG | Codex | two optional names quoted as one passed the name check | fixed: compared one by one; run; a test added |
| P22 | RISK | Codex | the release test does not see an empty left-behind folder | fixed: the claim is "files" |
| P23 | RISK | GLM | the folder check would always pass in the wrong folder | fixed: it fails without `dist/`; run |
| P24 | NIT | GLM | a site that sets `channel` would get the wrong advice | refuted: Playwright words that error otherwise; run |
| P25 | NIT | GLM | "stops for want of a token" had no run | refuted: run, and in the evidence |
| P26 | NIT | GLM | which guard has which list | fixed |
| P27 | BUG | GLM | scenario 1.5 read as if every skill lost its tests | fixed: it names the two folders |
| P28 | RISK | Codex | the repository root can have a `dist/` too | fixed: the claim is "a folder without a `dist/`" |
| P29 | RISK | GLM | the folder check missed the build with Keystatic's GitHub mode | fixed: one line in that test; run in a scratch copy |
| P30, P31 | NIT | GLM | a comparison covered two skills, not 29; a check's reach was not stated | fixed |
| P32 | RISK | full read | no test checks the left-behind folders through the git call for pinned skills, so a missed edit there stays green | fixed: a test case; the miss shown in a scratch suite |
| P33 | RISK | full read | the run with a fallback browser used specs that open no page | fixed: run again with `seo.spec.ts`, 11 passed |
| P34–P37 | NIT | full read | figures with no record, and files the builder must also touch | fixed |
| P38 | BUG | wording pass | "no test reaches" the pinned-skills call was false: section 11 of the test runs it, with other files | fixed: the sentence names what no test checks |
| P39 | BUG | wording pass | the step refuses a folder without a `dist/`, not every folder "without a build" | fixed: the sentence says `dist/` |
| P40 | RISK | wording pass | the outputs behind P32 and P33 were not in the evidence it was sent | answered: they went with the confirmation |
