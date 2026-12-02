# DIFF review: the language-versions spec, a page must list itself (2026-12-02)

Base `dbdedb36` (origin/main). Depth: Normal (the spec is copied into every new site, so not Light). Seat: Codex alone
(REVIEW-RULES; nothing in the High row). The host's fresh-eyes pass ran at round 1 (a Sonnet subagent that did not
write the change) and is logged. The script's warning that the standard pair was not met applies. Round 1 read the
whole diff with the evidence file (the test records); round 2 read the fixes with `--verify` and the prior findings.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 (head `da0e236c`) | Codex | 2 / 0 / 0 | "drops out of every set" overstates the gap; website-qa's skip sentence leaves out the empty-reason failure (pre-existing) |
| 1 | fresh-eyes | 0 / 0 / 4 | the same overstatement; astro-i18n-setup not updated; two CI comments |
| 2 (head `4bba94ab`) | Codex | 0 / 0 / 0 | every fix verified |

Tokens and time: round 1 Codex 43,582 (137 s); round 2 Codex 58,819 (107 s). Fresh-eyes: 116,599 tokens.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| R1-01 | BUG | Codex | a page that leaves itself out is still compared when another version lists it | fixed: spec comment, CI comment and BUGLOG row say "unless another version lists it" / "could escape" |
| R1-02 | BUG | Codex | website-qa: a site with no hreflang links still fails on an empty `data-versions-exempt` reason (pre-existing) | fixed: the sentence says so |
| F1-01 | NIT | fresh-eyes | same as R1-01; such a page also gets two messages | fixed with R1-01; both messages kept, both are true |
| F1-02 | NIT | fresh-eyes | `skills/astro-i18n-setup/SKILL.md` did not name the new rule | fixed |
| F1-03 | NIT | fresh-eyes | the first new CI case's comment said the headings "were never compared" | fixed |
| F1-04 | NIT | fresh-eyes | "a link to no page, with no set named" now fails on the self rule too | fixed: a comment says the case reads only the `/ci-lv-xx` line |

Not acted on: Codex marked the spec's existing Google attribution (line 70) unverifiable; unchanged by this diff.

## What was run

- The CI step "The language versions spec fires on each rule", cut out of `template-tests.yml` unchanged and run in an
  archive copy of the starter (bash 5, `-eo pipefail`): all 15 cases ok with the fix. The two new cases against the
  spec as on `dbdedb36`: both fail with "test status expected, wanted unexpected", that is, the old spec passed pages
  whose h2 counts differ.
- `make check` on `da0e236c`: exit 0. After round 1 only comments and docs changed: YAML loads, the step passes `bash -n`,
  `scripts/check_buglog_rows.sh` ok.
