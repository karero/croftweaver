# DIFF review: the Antigravity release test reads agy's three-line rm (2026-12-19)

Base `8ecd317e` (origin/main). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the
host's fresh-eyes pass in round 1 (a Sonnet subagent that did not write the change). The change
edits a maintainer tool's logic, so it is never Light. The script's warning that the standard pair
was not met applies. Not shipped to sites: the handoff zip does not hold the tool.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 0 / 0 | `rm -- <path> -unrelated` read as one path, because a word starting with `-` was always a flag |
| 1 | fresh-eyes | 0 / 0 / 4 | 53 inputs tried, none wrongly accepted; a docstring, a blank line, `\r`/`\f`/`\v` as blanks, the PR number |
| 2 | Codex | 1 / 0 / 0 | the first fix dropped the words before `--`: `rm -rf other -- <path>` was accepted |
| 3 | Codex | 0 / 0 / 0 | no findings |

Rounds 2 and 3 were earned by a BUG in the line before. Tokens: Codex 37,623 (138 s), 27,064
(74 s), 19,664 (56 s); fresh-eyes 97,437 (75 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex | `rm -- <path> -unrelated` returned True (predates the change; the export form inherits it) | fixed: words after `--` are paths |
| F2-01 | BUG | Codex | `rm -rf other -- <path>` returned True | fixed: words before `--` not starting with `-` count too; two tests |
| F1-02 | NIT | fresh-eyes | docstring said "a first line"; `&&` on one line is accepted too | fixed |
| F1-03 | NIT | fresh-eyes | two blank lines in `fixtures/README.md` | fixed |
| F1-04 | NIT | fresh-eyes | `\r`, `\f`, `\v` are blanks to `strip` and `shlex`, not to bash | not changed: the step was refused and never ran, and a test accepts CRLF on purpose |

## Tests

- `make test-agy-release` and the focused run (`-k excuses_only -k three_line -k identical_leftover`): OK.
  With the tool reverted to main, three tests fail (the three-line capture, the rejection list, and the
  whole-tool scenarios); with the change they pass.
- `make check` on the head before this trail: exit 0.
- Capture: `scripts/tests/fixtures/agy-1.5.25-export-cd-rm-refused.ndjson` is step 67 of run 2 of
  the 0.41 full test (both states), conversation ids zeros, nothing else edited. The command holds
  no personal value.
