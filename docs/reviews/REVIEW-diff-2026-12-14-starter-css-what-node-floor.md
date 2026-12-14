# DIFF review: starter css-what 8.1.0 and the December Node floor (2026-12-14)

Base `04247b01` (origin/main). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the
host's fresh-eyes pass in round 1 (a Sonnet subagent that did not write the change), logged. The
change edits the starter every new site installs, so it is never Light. The script's warning that the
standard pair was not met applies. Gate `20261214T150357Z-11652`.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 2 / 0 | the release-notes row's manual fix left `node-html-parser`'s old path; its removal condition was too weak; svgo with `css-what` 8 unmeasured |
| 1 | fresh-eyes | 0 / 1 / 2 | svgo with `css-what` 8 unmeasured; "no fixed svgo release yet" undated; the advisory not readable from the sandbox |
| 2 | Codex | 1 / 1 / 0 | the row said a sync brings the fix; the svgo comparison was a summary, not kept |
| 3 | Codex | 0 / 1 / 0 | earned by F2-01; the comparison ran on Node 26 only |

Tokens and time: Codex 63,055 (93 s), 58,528 (78 s), 46,753 (81 s). Fresh-eyes 93,075 (46 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex | copying only the `overrides` block leaves `node-html-parser`'s `css-select` 5 and `css-what` 6 | fixed: the row names `node-html-parser` ^9.0.22, the block, `npm install` and an `npm ls css-what` check |
| F1-02 | RISK | Codex | "drop the override once svgo asks for 8.1.0" ignores svgo's `css-select` 6, which asks for ^7 | fixed: drop it only once `npm ls css-what` without it lists 8.1.0 or newer only |
| F1-03 | RISK | Codex, fresh-eyes | svgo and its `css-select` 6 with the forced `css-what` 8 were not measured | fixed by measurement, below |
| F1-04 | NIT | fresh-eyes | "no fixed svgo release yet" holds only on the day it was checked | fixed: dated 2026-12-14 |
| F1-05 | NIT | fresh-eyes | the Node advisory's content rests on a page the reviewer could not read | refuted: the session read it on 2026-12-14 (title "Wednesday, December 9, 2026 Security Releases"; 17 CVEs, 4 High; fixed in 22.24.0, 24.24.0, 26.15.0) |
| F2-01 | BUG | Codex | the row said an existing site takes the fix with the next sync; `whats-new.sh` leaves a site's own `package.json` alone | fixed: the row says the owner makes the change by hand |
| F2-02 | RISK | Codex | the comparison was a summary, not kept | fixed: the script and its output are in `svgo-css-what-2026-12-14/` |
| F3-01 | RISK | Codex | the comparison ran on Node 26 only, not on 22 or 24 | re-sorted: rare. Both libraries are plain JavaScript, loaded through the same ESM import on every line, and CI builds the starter on 22 and 24. BUGLOG row of 2026-12-14 |

Round 3 had no BUG and its one RISK was re-sorted as rare, so no round 4 is owed.

## The svgo comparison

`svgo-css-what-2026-12-14/compare.mjs` runs svgo's `preset-default` on one SVG whose `<style>` holds
each of 30 selector forms (class, id, type, child, descendant, `+`, `~`, the attribute operators, the
case-insensitive flag, `:first-child`, `:nth-child(2n+1)`, `:not`, `:is`, `:has`, `:root`, a namespace,
an escaped `xml\:lang`, compounds and lists). It ran on Node 26.15.0 against two trees installed with
`npm ci`: one from main's lockfile (svgo's `css-what` 7.0.0), one from this change's (8.1.0). The two
outputs are byte-identical (SHA-256 `f161f979…d1978f` both), with no errors; `output.json` is that
output. Node 22 and 24 are not installed on this Mac; the PR's CI builds the starter on both.

## Why

The release check for 0.41 found three open Dependabot alerts (#19, #20, #21, medium, `css-what` before
8.1.0) and `npm audit` findings on the starter's lockfile, and Node security releases newer than the
starter's floor. The release waits on both.

## Tests

- `npm audit` on the new lockfile: 0 vulnerabilities. `npm run build` in the starter: exit 0.
- `bash scripts/check_node_floor.sh`: OK, 6 phrases in 4 files. `bash scripts/test_node_floor.sh`: all cases passed.
- The starter's Playwright suite: the PR's template-tests CI.
- `make check`: see the pull request.
