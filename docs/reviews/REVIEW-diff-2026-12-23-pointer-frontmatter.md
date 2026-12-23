# DIFF review: pointer skill description without a colon (2026-12-23)

Light depth, Codex. Trigger: the directory's Validate info note "Frontmatter value may be misread" on `directory-trial` 8f0a5a7e.

| Round | Tokens | Findings | Outcome |
|---|---|---|---|
| 1 | 15,879 | RISK guard accepted `[Croftweaver` and a quoted value with a bad escape | fixed |
| 2 (verify) | 18,800 | fix confirmed; RISK a tab after a colon and a bare `null` still passed | re-sorted: rare (no edit to this sentence produces them); covered anyway in the same line, checked by hand with probe values, not re-reviewed |

Checks: `make test-plugin` 37 passed, 0 failed, 1 skipped (release-tag test). With the colon restored, the test fails.
