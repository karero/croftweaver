# DIFF review: share cards keep the subtitles above the footer (2026-12-14)

Base `04247b01` (origin/main). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the
host's fresh-eyes pass (a Sonnet subagent that did not write the change). The change edits a script
every new site's starter ships, so it is never Light. The script's warning that the standard pair was
not met applies. The fresh-eyes pass belongs in round 1; it ran late, after round 3, on the final diff.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 0 / 0 | a fixed probe string did not bound every string: stacked marks below a letter still reached the footer |
| 2 | Codex | 1 / 0 / 0 | the round-1 fix crashed on an empty title with no subtitles, where the old layout drew a brand-only card |
| 3 | Codex | 0 / 0 / 0 | no findings; earned by round 2's BUG, which this change had introduced |
| late | fresh-eyes | 0 / 0 / 2 | a comment above the wrong exit; this trail's open `make check` line |

Tokens and time: Codex 41,628 (126 s), 33,042 (96 s), 32,188 (75 s). Fresh-eyes 85,510 (23 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex | `"Agjpqy"` does not bound all text; a subtitle of `g` with eight combining dots below reached the footer and `--check` passed | fixed: the height test measures the real title lines and subtitles where they are drawn; a test runs the reviewer's case, and a card that cannot clear the footer at 52pt stops with a message (tested) |
| F2-01 | BUG | Codex | `max(bottoms)` raised `ValueError` for an empty title with no subtitles | fixed: `max(bottoms, default=0)`; a test runs `main()` on that card |
| F4-01 | NIT | fresh-eyes | the "more than three lines" comment sat above the new height-only exit | fixed: each exit has its own comment |
| F4-02 | NIT | fresh-eyes | the trail's `make check` line was still open | fixed: the result is below |

Each round listed one UNVERIFIABLE item: the full test runs were reported, not rerun by the
reviewer. The repo's own checks below settle them.

## Why

A three-line title at the largest size with two subtitles drew the second subtitle over the footer
url, and `--check` passed the card. Found while drafting a share card for one of the maintainer's
sites. `docs/BUGLOG.md` row of 2026-12-11.

## Tests

- `python3 skills/new-website/scripts/tests/test_og_fonts.py`: 9 tests, OK. With main's generator
  swapped back in, the layout tests fail (subtitle ink to y=593, footer from y=583).
- Brand-kit tests `test_site_edits.py` and `test_e2e_site.py`: OK (their skips need a Node install).
- `make check` on a2a3a9a4: exit 0.
- CI on #682 found that `test_a_card_that_cannot_clear_the_footer_stops` depended on the font: stacked marks
  below a letter grew the ink on macOS's Helvetica Neue but not on DejaVu Sans, which CI installs, so the card fit
  and never stopped. The test now shortens the card instead, which no font can fit. A test-only change.
