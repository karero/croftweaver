# DIFF review: the pointer plugin without the words the directory refuses (2026-12-28)

PR #703. Normal depth (a skill's text): Codex alone (REVIEW-RULES), plus a fresh-eyes pass in round 1. Trigger: the plugin directory refused 0.42 (`AUTO_REFUSED`).

| Round | Tokens | Findings | Outcome |
|---|---|---|---|
| 1 | Codex 27,841; fresh-eyes 109,520 | RISK the guard scanned only the description of `plugin.json` | fixed: every prose field, `author.name` and LICENSE |
| | | RISK the guard missed several kinds of text the refusal lists | fixed: widened, with an example of each in the test |
| | | RISK "use a terminal" in the skill hints at commands | fixed: removed |
| | | RISK once live, addresses in the skill can stop an update that changes its text | accepted: the skill needs its links; written in the BUGLOG row |
| | | 5 NITs on wording | fixed |
| 2 (verify) | 31,236 | RISK the address guard knew only four domain endings | re-sorted: rare (the pointer links only croftweaver.com and github.com); covered anyway in the same line, tested, not re-reviewed |

Checks: `make check` exit 0 on the round 1 fixes; `make test-plugin` 38 passed, 0 failed, 1 skipped (release-tag test) on the last code change. Each of 0.42's three files, put back alone, makes the guard fail.

Not verified: that the directory accepts the text. It publishes no word list, and `claude plugin validate --profile directory --strict` passes the refused version too.
