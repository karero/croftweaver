# Plan: which ollama models the review script treats as cloud (B-TAGCLASS) (2026-12-03)

Status: plan, round 2. Nothing built. Closes row B-TAGCLASS in
`docs/reviews/OPEN-FINDINGS-independent-review.md` (deferred with the owner's sign-off of
2026-09-26 as "a design change") and the BUGLOG row of 2026-12-02 on `is_cloud_ollama_tag`.
Round 1 weighed asking the daemon about every model (a third answer, "unknown", at every caller);
its findings showed that touches every caller and most existing tests, so this round keeps the
name rule and adds one daemon check where a wrong answer leaks: under `--local-only`.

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

1. **A cloud model runs under `--local-only`.** ollama's library lists `gpt-oss:120b-cloud` and
   `gpt-oss:20b-cloud` today (evidence READ 5). Neither matches, so both count as local: under
   `--local-only` the script runs them, and the change goes to ollama.com.
2. **A pulled model counts as cloud.** `gpt-oss:120b`, the setup guide's model for 96 GB+
   machines (`setup-guide.md:223`), matches `:120b`: refused under `--local-only`, and outside it a
   gate-satisfying cloud reviewer whose review skips the window check. Scenario 22 of
   `test_failed_tier_report.sh` pins both as KNOWN WRONG.
3. **A cloud model under a plain name counts as local** (rare: `ollama cp` from a cloud model;
   whether the copy stays remote is not checked, evidence READ 5).

## What ollama reports (evidence READ 1, 2 and 5)

- ollama's source: `/api/tags` gives `remote_model` and `remote_host`, both `omitempty`, so a model
  without them carries neither key; `ollama list` prints size `-` exactly when `remote_model` is set
  (`cmd/cmd.go`). The server treats a model as remote when both are set.
- This Mac: `glm-5.3-flash:cloud` shows size `-` in `ollama list` and `remote_host` in `/api/tags`.
- The pull handler rewrites `:cloud` names into "the legacy-style suffixes `:<tag>-cloud` and
  `:cloud`" (a source comment).

## The change

1. **Name rule:** cloud when the name ends in `:cloud` or `-cloud`; the size endings go. The comment
   above the function is rewritten to match (it claims `:cloud` alone today). Every caller keeps
   calling it except the API routing at 1645, which tests the `:cloud` ending itself, so routing
   does not change: `:cloud` names go to ollama.com with `:cloud` cut off; every other name,
   `-cloud` included, goes to `OLLAMA_HOST`, the local daemon, which serves its own cloud models
   (not checked for a `-cloud` name over the API). A test asserts the URL and model sent for each.
2. **Under `--local-only` only, ask the local daemon** about the one model named, after the
   loopback check on `OLLAMA_HOST` (line 662), so only a loopback daemon is asked. CLI: `ollama
   list`; API: `curl --max-time 30` to `$OLLAMA_HOST/api/tags`, no key sent. The row is the one whose
   name is the model or the model plus `:latest` (as #663 matches `ollama ps`). Refuse, before any
   reviewer runs, when that row is remote (CLI: size `-`; API: a `remote_model` or `remote_host`),
   with "the local ollama lists it as a cloud model". Refuse when the list cannot be read, with its
   own message ("could not read the local ollama's model list"). A model not listed is not refused
   here: `ollama run` then fails on its own, as today.
3. Nothing else reads the daemon: a run without `--local-only` never does, so `SECOND_SEAT` and
   `--seat codex` runs stay as they are (the 2026-10-26 rule).

Auto-detect (line 613) keeps picking only `:cloud` names, which the name rule calls cloud, so the
two agree; it does not pick `-cloud` names (unchanged, out of scope).

## Tests

`test_failed_tier_report.sh`, through the script's own entry point (`run`). Model names are built at
runtime, because `check_model_agnostic.sh` matches the common shapes (`word:cloud`, `word:<n>b`).

- Scenario 22 flips on purpose: an unlisted `*:120b` runs under `--local-only` (labelled
  `ollama-local`, window checked), and outside it is a sanity pass, not a cloud reviewer. Putting a
  size ending back fails both.
- A `*-cloud` name: refused under `--local-only` by the name rule; outside it labelled
  `ollama-cloud` and gate-eligible. Dropping `-cloud` fails both.
- A plain name the stub `ollama list` shows with size `-`: refused under `--local-only`, CLI. The
  same with `/api/tags` showing `remote_host`, API. The same named bare while listed as `:latest`.
  Dropping the daemon check fails these.
- `ollama list` failing, and `/api/tags` unreachable: refused with the second message.
- Under `--local-only` with a non-loopback `OLLAMA_HOST`: refused as today, and the stub curl
  records no `/api/tags` call.
- A run without `--local-only` and with `OLLAMA_MODEL` set under `SECOND_SEAT=melious`: no `ollama
  list` call (scenario `sboth` gains that check).

Stubs: the stub `ollama list` prints the committed real capture, with the configured model's row
added as remote (the capture's own row, name swapped) or as local when a case asks for one. The stub
curl gains an `/api/tags` branch the same way; today a `/api/tags` call would fall into its chat
branch. Existing local runs stay unlisted, so they are not refused and keep asserting what they
assert now.

A local row needs a real capture of a pulled model, and none is on this Mac. Asking the maintainer
for one small pull, captured and then removed. Without it, the "listed as local" stub row is left
out and only "remote" and "not listed" are tested.

Fixtures (`ollama-0.40.19_2026-12-03_list.txt`, `…_api-tags.json`) go in
`skills/independent-review/scripts/fixtures/`, beside #663's. `check_model_agnostic.sh` would flag
their real names, so it skips that folder, with a comment: those files are captures of real output,
named by tool and version.

## Docs

B-TAGCLASS closes as fixed: one classifier serves enforcement, gate eligibility and routing, and
auto-detect picks a subset it agrees with. The BUGLOG row closes; `check_model_agnostic.sh`'s
comment naming B-TAGCLASS goes. Release notes: a pulled large model counts as local; `-cloud`
models count as cloud, so `--local-only` refuses them; `--local-only` refuses a model the local
ollama lists as cloud.

## Review

PLAN gate High: Codex and GLM 5.3, fresh-eyes at round 1. Then a red team: the change moves the
`--local-only` guard. DIFF gate: High, both seats.
