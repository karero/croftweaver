# DIFF review: starter css-select 7 under svgo, domutils 4.1.2 (2026-12-23)

Base `1b6db3c6` (origin/main). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the
host's fresh-eyes pass in round 1 (a Sonnet subagent that did not write the change), logged. The
change edits the starter every new site installs, so it is never Light; it is a fix for published
advisories, so it went to the DIFF gate without a separate PLAN gate, as #683 did. The script's
warning that the standard pair was not met applies. Gate `20261223T102105Z-22747`. Verdict: CLEAN.

| Round | Head | Artifact | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|---|---|
| 1 | `2c1a2194` | full since `1b6db3c6`, evidence 22,485 bytes | Codex | 0 / 1 / 0 | the row's claim of where svgo runs had no trace |
| 1 | `2c1a2194` | the same, with the same evidence | fresh-eyes | 0 / 1 / 2 | the drop condition passes without a fresh install; a site with no `svgo` entry; `astro dev` and imported package SVGs |
| 2 | `ddcb31e4` | delta since `2c1a2194`, evidence 32,938 bytes | Codex | 0 / 1 / 0 | "never on a visitor's request" is not true under `astro dev` |
| 3 | `037e75c9` | delta since `ddcb31e4`, the same evidence | Codex | 0 / 0 / 0 | the fix landed; nothing new |

Tokens and time: Codex 30,403 (46 s), 23,494 (31 s), 19,676 (28 s). Fresh-eyes 134,879 (93 s).
Total logged: 208,452.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | Codex; fresh-eyes as a NIT | the row said svgo reads only the owner's own SVGs at build time with `svgOptimizer` on, with no trace; `astro dev` also runs it, and an imported package SVG is not the owner's | fixed: the row says svgo runs only when a site sets `experimental.svgOptimizer` (the starter does not), on the SVG files the site imports, while `astro build` or `astro dev` runs. Support: the round 2 READ of every svgo and `svgOptimizer` use in `astro/dist` |
| F1-02 | RISK | fresh-eyes | the row's drop condition (`npm ls domutils` clean without the line) passes on an existing install without re-resolving | fixed: it needs a fresh `npm install` with no `node_modules` and no lockfile |
| F1-03 | NIT | fresh-eyes | a site on 0.40 or earlier has no `svgo` entry in `overrides`, so adding `css-select` alone leaves `css-what` 7 | fixed: such a site copies the starter's whole `overrides` block |
| F1-04 | RISK | host | the row, the evidence README and the commit said "six high advisories"; GitHub rates two high and four moderate, and one is memory growth | fixed: "six advisories, two high and four moderate", "CPU, memory or call-stack exhaustion on deeply nested or wide documents" (`gh api /advisories/<id>` for each) |
| F2-01 | RISK | Codex | "never on a visitor's request": under `astro dev` a request can run the load hook | fixed: the claim is removed |

Round 1's UNVERIFIABLE entries (advisory records, svgo's newest version, the old lockfile's audit)
were answered by READs in round 2's evidence. Round 3 had no finding, so no round 4 is owed.

## Notes

- Authority used: WORKTREE-WRITE and BRANCH-COMMIT, atom A (this session created the worktree's
  branch `fix/starter-domutils-advisories`).
- No PR comment with raw reviewer text was posted, matching this repo's recent PRs (#683, #694,
  #696); the raw outputs were kept in the session's scratch folder.
- The fresh-eyes pass started after round 1's Codex run, not beside it.
