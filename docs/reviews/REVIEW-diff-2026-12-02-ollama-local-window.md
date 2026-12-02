# DIFF review: the local ollama seat fails a review whose prompt filled half the model's window (2026-12-02)

Base `bc2aaaef` (origin/main). Code, tests, fixtures and docs: `independent_review.sh` reads the prompt's
token count and the loaded window on both transports (CLI `--verbose` and `ollama ps`; API `prompt_eval_count` and
`/api/ps`) and fails the local seat at half the window or more; `perl/ollama_window.pl` is new; the tests run against
unedited captures of ollama 0.40.19's real replies. Normal gate: Codex alone (nothing in the High row) plus the host's
fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The script's warning that the
standard pair was not met applies. Every round read the evidence file (the server log's truncation line, measured
token counts through the script's own request builder, the real captures, the test and mutation runs).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| Normal 1 (head `8e0def5a`) | Codex | 2 / 1 / 0 | a stale token-count file could pass a later run; `/api/ps` went without the key `/api/chat` sends; the half rule rests on one version |
| Normal 1 | fresh-eyes | 1 / 6 / 4 | the same stale file; where `OLLAMA_CONTEXT_LENGTH` is set; small machines; no next step for "no window"; `is_cloud_ollama_tag`; uncached counts; `:latest` untested; four wording and form points |
| Normal 2 (head `92d21761`) | Codex | 0 / 0 / 1 | "keeping the end, by its log" is more than the log shows; "most local reviews" unmeasured |
| Normal 3 (head `b25bb794`) | Codex | 0 / 0 / 0 | every fix verified |

Tokens and time: Codex 56,419 (104 s), 54,766 (146 s), 50,136 (85 s). Fresh-eyes: 130,132 tokens. The gate logged
291,453 in all.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| C1 | BUG | Codex | a stale `ollama.ptokens` in a reused raw folder could pass a run whose reply had no count | fixed: it joins the central stale-file clear; test `apistale` |
| C2 | BUG | Codex | `/api/ps` was called without the key `/api/chat` sends | fixed: the same stdin header; tests `apikeyps` and `oreal` (real curl) |
| C3 | RISK | Codex | the half rule rests on ollama 0.40.19 and its llamacpp runner | **open, for the maintainer**: a version that cut deeper, or counted only uncached tokens, would pass the check. Accept, or pin a version. Named in the BUGLOG row |
| F1 | BUG | fresh-eyes | = C1 | fixed with C1 |
| F2 | RISK | fresh-eyes | `OLLAMA_CONTEXT_LENGTH` is a server setting | fixed: the message says to set it where the ollama server starts and restart it |
| F3 | RISK | fresh-eyes | smaller machines will fail most local reviews | release-notes row says so; setting `num_ctx` in the request is a design change, left with C3 |
| F4 | RISK | fresh-eyes | "no window" gave no next step | fixed: the message names an unloaded model or an ollama that lists no window |
| F5 | RISK | fresh-eyes | `is_cloud_ollama_tag` treats `*:120b` and the like as cloud (older code) | new BUGLOG row, not fixed here |
| F6 | RISK | fresh-eyes | an ollama counting only uncached tokens | with C3 |
| F7 | RISK | fresh-eyes | `name:latest` untested | fixed: tests `locallatest` and `apilocallatest` |
| F8 | NIT | fresh-eyes | the stub's fixed NAME width | fixed: the stub widens the table for a longer name, as ollama does |
| F9 | NIT | fresh-eyes | SKILL.md wording | fixed |
| F10 | NIT | fresh-eyes | "keeping the end" | fixed in round 2 (N2-01) |
| F11 | NIT | fresh-eyes | the real CLI over-half run after the reorder was not completed | said in the PR: the 0.5b model looped past 600 s |
| N2-01 | NIT | Codex | the log gives the cut's size, not which tokens stay | fixed: the direction claim is gone from the comment and the BUGLOG row |
| N2-02 | — | Codex (unverifiable) | "most local reviews" is unmeasured | fixed: the row gives the measured window and a measured review size |

## What was run

- `bash skills/independent-review/scripts/test_failed_tier_report.sh` at `92d21761`: exit 0, 907 checks ok.
- `make check` at `92d21761`: exit 0. At `d5e47654` it failed two of this branch's own checks (a stub name too wide
  for its column, a message check not updated); `92d21761` fixed both.
- Mutations on `8e0def5a` (evidence READ 7): always passing, no `--verbose`, and `<=` for `<` each failed the cases
  aimed at them.
- Through the script's own call with a real model (evidence READ 5): a 115,164-byte diff, under the 120,000-byte
  limit, was cut from 45,751 to 16,386 tokens, with only a server-log warning.
