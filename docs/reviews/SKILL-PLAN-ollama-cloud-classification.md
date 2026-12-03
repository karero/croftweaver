# Plan: which ollama models the review script treats as cloud (B-TAGCLASS) (2026-12-03)

Status: plan, round 4. Nothing built. Fixes part of row B-TAGCLASS in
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

1. **Name rule:** cloud when the tag ends in `:cloud`, or its tag part ends in `-cloud`
   (`*:*-cloud`, so a local `point-cloud` stays local); the size endings go. The comment
   above the function is rewritten to match (it claims `:cloud` alone today). It decides the
   `--local-only` refusal, gate eligibility, the window check and the label. So outside
   `--local-only` a `-cloud` name is labelled `ollama-cloud`, counts for the gate, and skips the
   window check, as a `:cloud` name does.
2. **API routing (line 1645) follows the classifier, cutting the ending:** a `:cloud` name goes to
   ollama.com with `:cloud` cut off, as today; a `-cloud` name goes there with `-cloud` cut off
   (`gpt-oss:120b-cloud` is sent as `gpt-oss:120b`, the plain name ollama.com's API uses, evidence
   READ 3 and 5); every other name goes to `OLLAMA_HOST`. That is a change for the size names:
   today `gpt-oss:120b` goes to ollama.com, after it to the local daemon, and the cloud model is
   reached as `gpt-oss:120b-cloud`. One real call during the build checks that ollama.com accepts
   the cut `-cloud` name (the key read on the call's line as REVIEW-RULES shows, never printed).
   Release notes say how to name a sized cloud model. Tests assert the URL and model for each.
3. **Under `--local-only`, when the ollama seat will run (`OLLAMA_MODEL` set), ask the local
   daemon** about the one model named. A `:cloud` or `-cloud` name is already refused by name at
   line 634, before this. The read comes after the loopback check on `OLLAMA_HOST` (line 662), so
   only a loopback daemon is asked: `curl --noproxy '*' --max-time 30` to `<host>/api/tags`, no key
   sent, with the host built as `ollama_via_api` builds it, plus ollama's port 11434 when
   `OLLAMA_HOST` names none (`localhost` alone passes the loopback check, and curl would try port
   80). One small Perl reader like `perl/ollama_window.pl` reads it, on both transports (the
   structured fields, not `ollama list`'s display); `api_tools_ok` checks curl and Perl first, and
   its reason is the refusal's. The row is the one named the model or the model plus `:latest` (as #663
   matches `ollama ps`). Before any reviewer runs, refuse:
   - a row with `remote_model` or `remote_host`: "the local ollama lists it as a cloud model";
   - no such row: "the local ollama does not list it" (fail closed; `ollama run` would also try to
     download a missing model);
   - a list that cannot be read: "could not read the local ollama's model list"; curl or Perl
     missing: `api_tools_ok`'s own reason.
4. Nothing else reads `/api/tags`: a run without `--local-only` never does, so `SECOND_SEAT` and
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
- `/api/tags` unreachable: refused with the third message. Perl too old: refused with
  `api_tools_ok`'s reason.
- `OLLAMA_HOST=localhost`: the read goes to port 11434. `--local-only` with `OLLAMA_MODEL` unset:
  no read (as `test_base_check.sh` T6 runs today).
- A local name ending `-cloud` outside the tag (`point-cloud`) stays local.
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
the cloud capture's real name, so it skips files there named `ollama-*_api-tags-*`, with a comment:
captures of real output keep the names they printed.

## Docs

Instructions agents load: `SKILL.md:125` (what `--local-only` refuses) gains "a model the local
ollama does not list as local"; `onboarding.md:100,145` and `setup-guide.md:321-323` name `-cloud`
beside `:cloud`; the function comment drops its claim that ollama-review's `grep -v ':cloud$'` is
the same convention. That skill lives outside this repo and would list `-cloud` models as local:
flagged to the maintainer for cleanup, not changed here.

A BUGLOG row, found while planning, not fixed here: the existing `--local-only` API calls to the
loopback daemon (`/api/chat`, `/api/ps`) pass no `--noproxy`, so a set `http_proxy` without a
matching `NO_PROXY` may route the reviewed change through the proxy (not checked).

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
