# Plan: which ollama models the review script treats as cloud (B-TAGCLASS) (2026-12-03)

Status: plan, for review. Nothing built. Closes row B-TAGCLASS in
`docs/reviews/OPEN-FINDINGS-independent-review.md` (deferred with the owner's sign-off of
2026-09-26 as "a design change") and the BUGLOG row of 2026-12-02 on `is_cloud_ollama_tag`.

## What is wrong

`is_cloud_ollama_tag` in `skills/independent-review/scripts/independent_review.sh` calls a model
cloud when its name ends in `:cloud`, `:120b`, `:405b` or `:480b`. Its callers (lines at 4b50930f):

| Line | What it decides |
|---|---|
| 634 | under `--local-only`, refuse a cloud model (the guard that nothing leaves the machine) |
| 1515, 1529 | outside `--local-only`, a local model is a sanity pass only and does not satisfy the gate |
| 1581, 1677 | whether the local window check of #663 runs (CLI and API) |
| 1645 | API: send to `https://ollama.com` with `:cloud` cut off, or to `OLLAMA_HOST` |
| 2104 | the label, `ollama-cloud` or `ollama-local` |

Auto-detect (line 613) does not use it: it picks the first `ollama list` name ending in `:cloud`.

So a model pulled to this machine with a size ending, such as `gpt-oss:120b` (the setup guide's own
suggestion for 96 GB+ machines), is refused under `--local-only`. Outside it, the model counts as a
gate-satisfying cloud reviewer, and its review skips the window check, so a cut prompt counts.
Test scenario 22 of `test_failed_tier_report.sh` pins both wrong results as KNOWN WRONG.

In the other direction, a cloud model under a name with neither ending counts as local. Under
`--local-only` it would run, and the CLI would send the change to ollama.com. Examples:
`ollama cp glm-5.3-flash:cloud mymodel` (not checked that ollama allows copying a cloud model), or
`-cloud` tags from ollama's earlier naming (named in the BUGLOG row; not checked whether a current
ollama still serves them).

## What ollama itself reports (captured 2026-12-03, ollama 0.40.19, this Mac)

- Docs (docs.ollama.com/cloud/models.md, read 2026-12-03): in the app, CLI and local API, cloud
  models use "the `:cloud` name, such as `gemma4:cloud`". Direct requests to ollama.com use the
  name `/api/tags` there returns, "such as `gemma4:31b`", with no ending.
- `ollama list`: `glm-5.3-flash:cloud    3e780905abc0    -       10 days ago`. The size of a
  cloud model is `-`.
- Local `/api/tags`: the same model carries `"remote_model":"glm-5.3-flash"` and
  `"remote_host":"https://ollama.com"`, and `"size":317`. A pulled model has no `remote_host`
  (not checked here: no pulled model is on this Mac now).

## Options

**A. Name only:** cloud when the name ends in `:cloud` or `-cloud`; the size endings go. Five lines.
It fixes the pulled `gpt-oss:120b` case. It leaves a renamed cloud model judged local, which under
`--local-only` sends the change away.

**B. Ask the local daemon, then the name (recommended).** One function, `ollama_locality <model>`,
answers `cloud`, `local` or `unknown`:

1. Read the local daemon's `/api/tags` (the CLI path reads `ollama list` instead, so no curl is
   needed there): listed with a `remote_host` (API) or size `-` (CLI) is `cloud`; listed without is
   `local`.
2. Not listed, or the daemon cannot be read: the name decides, `:cloud` or `-cloud` is `cloud`,
   anything else `unknown`.

Read once per run, before the guard at line 634, and kept in a variable. Every caller reads that
one answer:

- `--local-only` runs only on `local`. `cloud` is refused as today. `unknown` is refused too, with a
  message naming why (not listed by the local daemon, so it cannot be shown to be local).
- Outside `--local-only`, `cloud` and `unknown` are treated as cloud for the gate and the label (a
  direct ollama.com name with `OLLAMA_HOST` at ollama.com is `unknown`), and `local` stays a sanity
  pass. The window check runs on `local` only.
- Auto-detect keeps its `:cloud` pick; whether to also pick by `remote_host` is out of scope.

B costs one daemon read per run (it is already up for every local review) and a parser (`perl`,
like `perl/ollama_window.pl`, for the API JSON; `awk` on `ollama list` for the CLI, as #663 reads
`ollama ps`).

## Tests (option B)

In `test_failed_tier_report.sh`, through the script's own entry point (`run`), against stubs that
print the committed real captures (`ollama-0.40.19_2026-12-03_list.txt`,
`ollama-0.40.19_2026-12-03_api-tags.json`), with the model name swapped in as #663's stubs do.
Model names are built at runtime: `check_model_agnostic.sh` forbids a literal tag in the skill.

- Scenario 22 changes on purpose: a size-ending tag the daemon lists as local runs under
  `--local-only`, and outside it is a sanity pass, not a cloud reviewer.
- A plain name the daemon lists as remote (size `-`, or `remote_host`) is refused under
  `--local-only`, on both transports.
- A `-cloud` name the daemon does not list is refused under `--local-only`.
- A name the daemon does not list and with no ending is refused under `--local-only` with the
  "cannot be shown to be local" message, and outside it is labelled cloud.
- A daemon that cannot be read: the name decides, as above.
- Mutations: drop the `remote_host` test, drop `-cloud`, put a size ending back; each must fail a
  named case.

## Docs

`OPEN-FINDINGS-independent-review.md` row B-TAGCLASS and the BUGLOG row close as fixed in the PR;
the `check_model_agnostic.sh` comment naming B-TAGCLASS is updated; `SKILL.md` and
`setup-guide.md` get one sentence each if they describe the tag rule (to check while building).
Release notes: a pulled large model now counts as local, and `--local-only` refuses a model the
local daemon does not list.

## Review

PLAN gate: Codex and GLM 5.3 (REVIEW-RULES). Then a red team: the change moves the line of the
`--local-only` guard. DIFF gate: High (a security boundary), both seats.
