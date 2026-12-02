# DIFF review: BUGLOG row for the ship test's rare setup failure; the ollama-seat row checked again; one decision row (2026-12-02)

Base `33e46db7` (origin/main). Docs only: two BUGLOG rows and one DECISIONS_PENDING row. The gate started Light (log
rows, REVIEW-RULES), with Codex at medium effort. Light round 2, its one extra round, found a BUG, so Light ended and
the gate went to Normal from round 1: Codex alone (nothing in the High row) plus the host's fresh-eyes pass (a Sonnet
subagent that did not write the change), logged. The script's warning that the standard pair was not met applies.
Every round read the evidence file (failure logs, loop output, the in-hook harness, a captured object-state run, the
ollama seat's code).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| Light 1 (head `7a28b5fa`) | Codex | 1 / 1 / 0 | "ruled out" overstated what passing runs show; start-marker recall alone does not measure a window |
| Light 2 (head `0e0f1532`) | Codex | 1 / 1 / 0 | an inferred writer in the `rm` sentence; the BUGLOG row still named the start marker alone |
| Normal 1 (head `5466da3f`) | Codex | 0 / 1 / 0 | a measured limit is for one model and setup, and supports rather than proves a cap |
| Normal 1 | fresh-eyes | 0 / 3 / 4 | "unreadable" should be "missing"; the load figure's timing; how to keep the work folder; four wording and form points |
| Normal 2 (head `e1c99158`) | Codex | 1 / 1 / 0 | local reviews outside `--local-only` are affected too; the diagnostics would stop at the first failure under `set -e` |
| Normal 3 (head `6a05dfa8`) | Codex | 0 / 0 / 0 | every fix verified |

Tokens and time: Codex 46,797 (Light 1), 34,575 (Light 2), 57,672 (108 s), 44,209 (135 s), 68,120 (67 s). Fresh-eyes:
113,408 tokens.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| L1-01 | BUG | Codex | "Tried and ruled out" overstates passing runs | fixed: "not reproduced (which does not rule a cause out)" |
| L1-02 | RISK | Codex | start-marker recall alone does not measure the window | fixed: markers at start, middle and end, and a shorter control |
| L2-01 | BUG | Codex | "something still wrote there after the push returned" is inferred | fixed: the sentence keeps the error and drops the inference |
| L2-02 | RISK | Codex | the BUGLOG row still named the start marker alone | fixed: it names the same method as the decision row |
| N1-01 | RISK | Codex | a measured limit is not a proven cap for other prompts or models | fixed: "for that model and setup only", "supports a limit rather than proving one" |
| F1-01 | RISK | fresh-eyes | "cannot read for a moment" vs the author's own test, which points to missing | fixed: a captured run (evidence READ 7) shows a missing commit object gives exactly both logged messages |
| F1-02 | RISK | fresh-eyes | load 564 was at the start of the whole push, not at the step | fixed |
| F1-03 | RISK | fresh-eyes | "keep the work folder" needs a how; add process and ref checks | fixed |
| F1-04 | NIT | fresh-eyes | "every run on its own passed" claims more than recorded | fixed: three runs, load 34 to 84 |
| F1-05 | NIT | fresh-eyes | the pushes' grouping and load timing | fixed |
| F1-06 | NIT | fresh-eyes | the logs cite the site copy's line numbers | fixed: both given |
| F1-07 | NIT | fresh-eyes | the decision row lacks Options and Recommendation, and plain words | fixed |
| N2-01 | BUG | Codex | local reviews outside `--local-only` are affected too | fixed |
| N2-02 | RISK | Codex | diagnostics under `set -e` stop at the first failing command | fixed: `set +e` for each, the step's own status kept |

## What was run

- `bash scripts/check_buglog_rows.sh`: "448 rows, none twice". `bash scripts/check_clean.sh`: OK.
- The object-state run (evidence READ 7): in a throwaway repo, the newest commit's loose object deleted, made unreadable,
  or emptied, then a push and a commit. Missing: "needs force" and "fatal: could not parse HEAD" with nothing before
  them; unreadable or empty: an `error:` line first.
- The bug itself was not reproduced; the row says what was tried.
