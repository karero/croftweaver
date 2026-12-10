# DIFF review: the ship push test keeps its work folder and diagnoses on any stop (2026-12-10)

Base `98f8bb45` (origin/main); round 1 head `4a810f88`, round 2 head `0f79a6f4`, final `4ccf3a76`. Normal depth, Codex alone (`--seat codex`, REVIEW-RULES) plus the host's fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The change is template test code that is copied into users' sites (or, for the page-links fix, a skill script), so the gate is Normal, not Light. The script's warning that the standard pair was not met applies. The brief of every round carried the author's test records, with the fix and without it (`--evidence`).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 0 / 0 | No findings; probes of the trap body on bash 3.2 and 5.3 |
| 1 | fresh-eyes | 0 / 1 / 3 | a run killed by a signal now keeps its folder and the new line names the wrong causes; an overclaiming CI comment; a stale comment; the template marker |
| 2 | Codex | 1 / 0 / 0 | the wording promised a diagnosis after a signal, but bash 3.2 runs no EXIT trap on one |

Tokens and time: Codex 40,882 (64 s), 39,591 (57 s). Fresh-eyes 76,543 (89 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | fresh-eyes | a signal stop keeps the folder, and the line names the wrong causes | fixed in wording: the line and the comment name a signal; keeping the folder is deliberate (the row asks for it on any stop) |
| F1-02 | NIT | fresh-eyes | the CI comment says "whatever stopped it" | fixed: it says the step covers a stop with no failing command, by an explicit exit |
| F1-03 | NIT | fresh-eyes | the comment above `rg_err` reads as if the ERR trap decides everything | not changed: it still describes the "Stopped at" line, which the ERR trap decides |
| F1-04 | NIT | fresh-eyes | the template marker | not changed: the marker is set at release |
| N2-01 | BUG | Codex | on bash 3.2 a signal runs no EXIT trap, so the signal wording was wrong there | fixed in wording: the line and the comment say bash 3.2 runs no EXIT trap on a signal; no trap handler added (a wording BUG, no round owed) |

Codex also listed, each round, claims it could not check from the diff or the records (installed Astro, Playwright and Chromium; the author's earlier runs). The author ran each of them; the records are in the review's `--evidence` files, not committed.

## Tests

- CI step "Publish classifier stopped by an explicit exit keeps its work folder" run in a built copy of the starter: with the fix it exits 0; with origin/main's file it fails ("the output lacks: No failing command was caught"). A whole clean run of the fixed file prints "96 publish outcomes classified correctly … 542 checks on real git", exit 0.
- `make check` on the final head: see the PR.
