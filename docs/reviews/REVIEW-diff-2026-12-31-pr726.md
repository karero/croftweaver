# DIFF review — PR 726 — page text cannot close the starter's search-data (JSON-LD) block
Base `4aa5a3aa0362912394fcc6680ca5319807068d9d` · depth: High (security boundary: text reaching a script element) · verdict: **PASS, no BUG or RISK open** · authority used: POST, WORKTREE-WRITE, BRANCH-COMMIT — atom A, this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers: version, model, effort, sandbox | seconds, tokens per seat | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `94dded89` | full diff from the base without `docs/reviews/`, with evidence | codex-cli 0.180.0, gpt-6.1-sol, medium (config.toml), read-only · GLM 5.3 on melious, text only · fresh-eyes claude-sonnet-5-6 subagent, high | 77 s, 49,045 · 104 s, 17,520 · 291 s, 154,970 | 0/1/2 |
| Final full read | `805508e5` | the whole change at that head, with evidence | a fresh claude-opus-5-6 subagent, high | 344 s, 168,570 | 0/0/1 |
| Wording pass on the last fix | `ab733fea` | delta since `805508e5` (`base:` 805508e5) | codex, as above, `--wording-pass` | 62 s, 26,012 | 0/0/0 |

| id | Sev | Source | Round | Finding — one line | Status | Evidence |
|---|---|---|---|---|---|---|
| R1-01 | RISK | GLM | 1 | The new CI step may run without the starter's packages or Chromium | refuted (final full read verified) | `template-tests.yml`: same job, `npm ci` line 141, `playwright install --with-deps chromium` line 223, the step at 501 |
| R1-02 | NIT | GLM | 1 | `probe['$page']` in the heredoc reads like a literal placeholder | fixed, externally reverified | `805508e5` |
| R1-03 | NIT | GLM | 1 | The first check's message did not say what it asserts; a broken block prints two FAIL lines | message fixed, externally reverified; the two lines kept, they report different things | `805508e5` |
| F-01 | NIT | full read | — | `schema-markup/SKILL.md` said nothing about escaping, so a component written from it alone could be unescaped | fixed, externally reverified | `ab733fea` |

Follow-ups: none.
Notes: UNVERIFIABLE asked: Codex 3, GLM 2, fresh-eyes 2, full read 1; confirmed as findings: 0.
React 19.3.1 was rendered with and without the `.replace` (evidence, READ 5); Next.js itself was not installed or run.
Test against origin/main's `Base.astro`: it fails. Against the branch: 7 of 7 pass. The new CI step has not yet run on Linux.
`make check` passed on `ab733fea`; the commit adding this record was checked with `scripts/check_clean.sh` only.
