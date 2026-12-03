# Plan: which ollama models the review script treats as cloud (B-TAGCLASS) (2026-12-03)

Status: plan, round 3. Nothing built. Fixes part of row B-TAGCLASS in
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
   whether the copy stays remote is not checked, evidence READ 5). If the copy keeps the remote
   fields, the daemon check below refuses it; if it drops them, the daemon itself treats the copy as
   local by the same fields (not checked), so it would not reach ollama.com.

## What ollama reports (evidence READ 1, 2 and 5)

- ollama's source: `/api/tags` gives `remote_model` and `remote_host`, both `omitempty`, so a model
  without them carries neither key (which code fills them for `/api/tags` was not found; the
  daemon's own remote test reads the same two fields from the model's config); `ollama list` prints size `-` exactly when `remote_model` is set
  (`cmd/cmd.go`). The server treats a model as remote when both are set.
- This Mac: `glm-5.3-flash:cloud` shows size `-` in `ollama list` and `remote_host` in `/api/tags`.
- The pull handler rewrites `:cloud` names into "the legacy-style suffixes `:<tag>-cloud` and
  `:cloud`" (a source comment).

## The change

1. **Name rule:** cloud when the name ends in `:cloud` or `-cloud`; the size endings go. The comment
   above the function is rewritten to match (it claims `:cloud` alone today). It decides the
   `--local-only` refusal, gate eligibility, the window check and the label. So outside
   `--local-only` a `-cloud` name is labelled `ollama-cloud`, counts for the gate, and skips the
   window check, as a `:cloud` name does.
2. **API routing (line 1645) tests the `:cloud` ending itself**, no longer the classifier. That is a
   change: today the size names go to ollama.com; after it they go to `OLLAMA_HOST`, the local
   daemon, like every name without `:cloud`. A `:cloud` name still goes to ollama.com with
   `:cloud` cut off. A `-cloud` name goes to the local daemon, which serves cloud models it lists
   (not checked for a `-cloud` name over the API; the PR says so). Tests assert the URL and model.
3. **Under `--local-only` only, ask the local daemon** about the one model named, after the
   loopback check on `OLLAMA_HOST` (line 662), so only a loopback daemon is asked: `curl --max-time
   30` to `$OLLAMA_HOST/api/tags` (default `127.0.0.1:11434`), no key sent, read with a small Perl
   reader like `perl/ollama_window.pl`, on both transports (the structured fields, not `ollama
   list`'s display). The row is the one named the model or the model plus `:latest` (as #663
   matches `ollama ps`). Before any reviewer runs, refuse:
   - a row with `remote_model` or `remote_host`: "the local ollama lists it as a cloud model";
   - no such row: "the local ollama does not list it" (fail closed; `ollama run` would also try to
     download a missing model);
   - a list that cannot be read, or curl or Perl missing: "could not read the local ollama's model
     list".
4. Nothing else reads the daemon: a run without `--local-only` never does, so `SECOND_SEAT` and
   `--seat codex` runs stay as they are (the 2026-10-26 rule).

Auto-detect (line 613) keeps picking only `:cloud` names, which the name rule calls cloud, so the
two agree; it does not pick `-cloud` names (unchanged, out of scope).

## Tests

`test_failed_tier_report.sh`, through the script's own entry point (`run`). Model names are built at
runtime, because `check_model_agnostic.sh` matches the common shapes (`word:cloud`, `word:<n>b`).

- Scenario 22 flips on purpose, for each of `:120b`, `:405b` and `:480b`: listed as local, it runs
  under `--local-only` (labelled `ollama-local`, window checked); outside it, it is a sanity pass,
  not a cloud reviewer; over the API it goes to `OLLAMA_HOST`. Putting any one size ending back
  fails its cases.
- A `*-cloud` name: refused under `--local-only` by the name rule; outside it labelled
  `ollama-cloud` and gate-eligible. Dropping `-cloud` fails both.
- A plain name `/api/tags` lists with `remote_model` and `remote_host`: refused under
  `--local-only`, on both transports; the same named bare while listed as `:latest`. A plain name
  listed as local runs; one not listed is refused. Dropping the daemon check, or inverting it,
  fails these.
- `/api/tags` unreachable: refused with the third message.
- Under `--local-only` with a non-loopback `OLLAMA_HOST`: refused as today, and the stub curl
  records no `/api/tags` call.
- A run without `--local-only` and with `OLLAMA_MODEL` set under `SECOND_SEAT=melious`: no
  `/api/tags` call (scenario `sboth` gains that check).

Stubs: the stub curl gains an `/api/tags` branch (today such a call would fall into its chat
branch). It prints a committed real capture with the run's model swapped in: the cloud model's row
for a remote case, and a pulled model's row for a local one, which is the default, so every
existing `--local-only` run is listed as local and keeps asserting what it asserts now.

The local row needs a real capture of a pulled model, and none is on this Mac now. The plan asks
the maintainer for one small pull, captured (`ollama list`, `/api/tags`, and a run of a name not
listed) and then removed. The build waits on it.

Fixtures (`ollama-0.40.19_2026-12-03_api-tags-cloud.json`, `…_api-tags-local.json`) go in
`skills/independent-review/scripts/fixtures/`, beside #663's. `check_model_agnostic.sh` would flag
their real names, so it skips files there named like a capture (`<tool>-<version>_<date>_*`), with
a comment: captures of real output keep the names they printed.

## Docs

B-TAGCLASS stays open, narrowed: the size endings are gone and `--local-only` asks the daemon, but
gate eligibility and routing still go by name, not by the daemon's fields as the row asks. The
BUGLOG row closes. A new BUGLOG row: the check reads ollama 0.40.19's fields; a later ollama that
renamed them would make every listed model look local, so the tested version is named there.
Release notes: a pulled large model counts as local; `-cloud` models count as cloud, so
`--local-only` refuses them; `--local-only` refuses a model the local ollama lists as cloud or does
not list.

## Review

PLAN gate High: Codex and GLM 5.3, fresh-eyes at round 1. Then a red team: the change moves the
`--local-only` guard. DIFF gate: High, both seats.
