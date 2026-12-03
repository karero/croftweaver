# Plan: which ollama models the review script treats as cloud (B-TAGCLASS) (2026-12-03)

Status: plan, round 5 (ollama's host rule and list code read at the v0.40.19 tag, READ 8). Nothing built. Fixes part of row B-TAGCLASS in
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
3. **A cloud model under a plain name counts as local.** `ollama cp` of a cloud model is refused
   by ollama 0.40.19 (`Error: source "glm-5.3-flash:cloud" is invalid`, evidence READ 6), so that
   route is closed; `ollama create` from a cloud model is not checked. The daemon check below
   refuses any such name the daemon lists as remote.

## What ollama reports (evidence READ 1, 2, 5 and 8)

- ollama's source: `/api/tags` gives `remote_model` and `remote_host`, both `omitempty`, so a model
  without them carries neither key. At the v0.40.19 tag, `listModels` (`server/model_list.go`) copies
  both from the model's config for every row it lists (READ 8); `ollama list` prints size `-` exactly
  when `remote_model` is set (`cmd/cmd.go`, main). The server treats a model as remote when both are set.
- This Mac: `glm-5.3-flash:cloud` shows size `-` in `ollama list` and `remote_host` in `/api/tags`.
  A pulled `qwen2.5:0.5b` shows its size and carries neither remote field (READ 6, one capture
  holding both rows). `ollama run` of a name not on the machine tries to pull it ("pulling
  manifest … Error: pull model manifest: file does not exist").
- ollama.com (READ 6, one call each with the maintainer's key): its `/api/tags` lists `gpt-oss:120b`,
  and `/api/chat` answers both `gpt-oss:120b` and `gpt-oss:120b-cloud`.
- The pull handler rewrites `:cloud` names into "the legacy-style suffixes `:<tag>-cloud` and
  `:cloud`" (a source comment).

## The change

1. **Name rule:** cloud when the tag ends in `:cloud`, or its tag part ends in `-cloud`
   (`*:*-cloud`: a name with no tag, such as `point-cloud`, stays local; `data:point-cloud` counts as
   cloud); the size endings go. The comment
   above the function is rewritten to match (it claims `:cloud` alone today). It decides the
   `--local-only` refusal, gate eligibility, the window check and the label. So outside
   `--local-only` a `-cloud` name is labelled `ollama-cloud`, counts for the gate, and skips the
   window check, as a `:cloud` name does.
2. **API routing (line 1645) follows the classifier:** a `:cloud` name goes to ollama.com with
   `:cloud` cut off, as today; a `-cloud` name goes there unchanged (ollama.com answers it, READ 6);
   every other name goes to `OLLAMA_HOST`. That is a change for the size names: today
   `gpt-oss:120b` goes to ollama.com, after it to the local daemon, and the cloud model is reached
   as `gpt-oss:120b-cloud`. Release notes say so. Tests assert the URL and model for each.
3. **Under `--local-only`, when the ollama seat will run (`OLLAMA_MODEL` set), ask the local
   daemon** about the one model named. A `:cloud` or `-cloud` name is already refused by name at
   line 634, before this. The read comes after the loopback check on `OLLAMA_HOST` (line 662), so
   only a loopback daemon is asked: `curl --noproxy '*' --max-time 30` to `<host>/api/tags`, no key
   sent. One helper, `ollama_local_url`, builds the host for this read and for the existing
   `/api/chat` and `/api/ps` calls alike, by ollama's own rule (`envconfig/config.go` `Host()`
   at the v0.40.19 tag, READ 8): no scheme means `http` and port 11434; `http://` with no port means
   80; `https://` means 443; unset means `http://127.0.0.1:11434`. On this Mac `ollama ps` reached the
   daemon with `OLLAMA_HOST` unset, `localhost`, `127.0.0.1` and `http://localhost:11434`, and not
   with `http://localhost` or `https://localhost` (READ 8). So the check asks the daemon the CLI
   itself reaches. Today's `/api/chat` call sends a bare `localhost` to port 80 (line 1648); this
   fixes that. One small Perl reader like `perl/ollama_window.pl` reads it, on both transports (the
   structured fields, not `ollama list`'s display); `api_tools_ok` checks curl and Perl first, and
   its reason is the refusal's. `api_tools_ok` and the new helpers move above line 634, since this
   check runs at startup and the script defines them later today (line 1539). The row is the one named the model or the model plus `:latest` (as #663
   matches `ollama ps`). Before any reviewer runs, refuse:
   - a row with `remote_model` or `remote_host`: "the local ollama lists it as a cloud model";
   - no such row: "the local ollama does not list it" (fail closed; `ollama run` would also try to
     download a missing model);
   - either read failing (a stopped daemon fails the first): "could not reach the local ollama at
     <host>"; curl or Perl missing: `api_tools_ok`'s own reason (so `--local-only` now needs curl
     and Perl 5.10 with JSON::PP on the CLI transport too; the docs say so);
   - a daemon version (`/api/version`, read the same way first) not in the script's list of tested
     versions, today `0.40.19`: "--local-only stops: the local ollama is <v>, and this toolkit's
     check of cloud models was tested on <list> only. Use a tested ollama version." The list lives in one data file, `scripts/ollama_tested_versions.txt`; adding a
     version is the maintainer's job (a fresh `/api/tags` capture with a cloud and a pulled row,
     then the stub tests), written in `setup-guide.md`. `SKILL.md:125` tells agents to stop and
     report this refusal, never to edit the list. The maintainer chose refusal over a warning on
     2026-12-03, since renamed fields would make a cloud model look local.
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
- The daemon down (both reads fail, the `down` stub mode): refused with "could not reach". `/api/version` giving another version:
  refused with the version message; dropping the version check fails it. Perl too old: refused with
  `api_tools_ok`'s reason.
- `OLLAMA_HOST=localhost`: the `/api/tags` read, `/api/chat` and `/api/ps` all go to port 11434;
  `OLLAMA_HOST=http://localhost`: all to port 80, as `ollama run` would. `--local-only` with `OLLAMA_MODEL` unset:
  no read (as `test_base_check.sh` T6 runs today), asserted from the stub's call log.
- A name with no tag ending `-cloud` (`point-cloud`) stays local; `data:point-cloud` is cloud.
- Under `--local-only` with a non-loopback `OLLAMA_HOST`: refused as today, and the stub curl
  records no `/api/tags` call.
- A run without `--local-only` and with `OLLAMA_MODEL` set under `SECOND_SEAT=melious`: no
  `/api/tags` or `/api/version` call (scenario `sboth` gains that check).

Stubs: the stub curl gains an `/api/tags` branch (today such a call would fall into its chat
branch), set per run by `STUB_API_TAGS`: `local` (a pulled model's real row, the run's model
swapped in), `remote` (the cloud model's real row, swapped), `missing` (the real list without the
run's model), `down` (curl fails on both endpoints); `/api/version` answers the real capture unless
`STUB_OLLAMA_VERSION` names another. With no `STUB_API_TAGS` the branch records the call and fails.
That failure alone proves nothing, since a caller may ignore it, so every test above that must make
no read (non-loopback host, `-cloud` name, `OLLAMA_MODEL` unset, `sboth`) asserts the call log holds
no `/api/tags` or `/api/version` line. Existing `--local-only` runs set `local` and keep asserting
what they assert now. A `-cloud` name under `--local-only` asserts no
`/api/tags` call was made, which shows the name refusal comes first.

The local row is a real capture: the maintainer allowed one small pull on 2026-12-03, captured and
removed again (READ 6).

Fixtures (`ollama-0.40.19_2026-12-03_api-tags-both.json`, one real reply with a pulled and a cloud
row, and `…_api-version.json`) go in
`skills/independent-review/scripts/fixtures/`, beside #663's. `check_model_agnostic.sh` would flag
the cloud capture's real name, so it excludes that one file by exact path, as it excludes its
others, with its "EXCEPT" comment updated: captures of real output keep the names they printed. The
`remote` stub's pattern for that row's model is built at runtime too.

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
BUGLOG row closes. Release notes: a pulled large model counts as local; over the HTTP API, `gpt-oss:120b` and other
size names now go to the local ollama, so a cloud session names the cloud model `…-cloud`; a local model whose tag ends in `-cloud`
(`data:point-cloud`) is now taken for a cloud model (refused under `--local-only`, and outside it
sent to ollama.com); `--local-only` refuses any ollama version except 0.40.19 (older and newer alike), and needs curl
and Perl on the CLI transport too; `-cloud` models count as cloud, so
`--local-only` refuses them; `--local-only` refuses a model the local ollama lists as cloud or does
not list.

## Review

PLAN gate High: Codex and GLM 5.3, fresh-eyes at round 1. Then a red team: the change moves the
`--local-only` guard. DIFF gate: High, both seats.
