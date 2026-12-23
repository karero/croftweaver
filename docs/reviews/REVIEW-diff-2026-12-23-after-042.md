# DIFF review: follow-ups after 0.42 (2026-12-23)

Base `5b84c81d` (origin/main). Normal depth, Codex alone (REVIEW-RULES), plus the host's
fresh-eyes pass in round 1 (a Sonnet subagent that did not write the change), logged. The change
is text only: `docs/BUGLOG.md` and `skills/keystatic-setup/SKILL.md`; the second is never Light.
Gate `20261223T195517Z-2609`. Verdict: CLEAN.

| Round | Head | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|---|
| 1 | `147612c0` | Codex | 1 / 0 / 0 | the Keystatic release-notes row still said two-stage was not tested |
| 1 | the fix of that | fresh-eyes | 0 / 2 / 3 | the preview login's cause; the `css-select` drop condition retired with its row; wording |
| 2 | `b4c7656b` | Codex | 0 / 0 / 0 | the fixes landed; nothing new |

Codex 49s (37417 tokens) in round 2 and 44s (29932 tokens) in round 1; fresh-eyes 112,368 tokens (36 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex | the closed Keystatic row said "tested only single-stage" and "not tested: a two-stage site" | fixed |
| F1-02 | RISK | fresh-eyes | the skill said login works only on the live address, without saying the preview's secrets were never set | fixed |
| F1-03 | RISK | fresh-eyes | closing the domutils row retired the condition for dropping `css-select` | fixed: a row of its own |
| F1-04 | NIT | fresh-eyes | "`npm run ship` fails" is inferred | fixed: "would fail (not run)" |
| F1-05 | NIT | fresh-eyes | a parenthesis that did not parse | fixed |
| F1-06 | NIT | fresh-eyes | small details of closed rows are not in the notes | no change: harmless |
| F1-07 | BUG | host | the agy row gave 0.41's failure the wrong cause | fixed |
