# Plan: which ollama models the review script treats as cloud, by name (2026-12-03)

Status: plan, cut to the small fix on 2026-12-03 (the maintainer agreed to it in the Croftweaver manager's
session). Built on branch `fix/ollama-cloud-by-name`; the DIFF review trail is
`REVIEW-diff-2026-12-03-ollama-cloud-by-name.md`. It closes the BUGLOG row of 2026-12-02 on
`is_cloud_ollama_tag` and narrows row B-TAGCLASS in `docs/reviews/OPEN-FINDINGS-independent-review.md`. Measurements and source reads: the
evidence file, READ 1 to 8. An earlier, larger version also asked the local ollama about the model under
`--local-only`. That part, the host and port rule, and a list of tested ollama versions move to one BUGLOG
row (below); they are not built here.

## What is wrong

`is_cloud_ollama_tag` in `skills/independent-review/scripts/independent_review.sh` calls a model cloud
when its name ends in `:cloud`, `:120b`, `:405b` or `:480b`. Its callers (lines at f13185c4):

| Line | What it decides |
|---|---|
| 634 | under `--local-only`, refuse a cloud model (the guard that nothing leaves the machine) |
| 1515, 1529 | outside `--local-only`, a local model is a sanity pass only and does not satisfy the gate |
| 1581, 1677 | whether the local window check of #663 runs (CLI and API) |
| 1645 | API: send to `https://ollama.com` with `:cloud` cut off, or to `OLLAMA_HOST` |
| 2104 | the label, `ollama-cloud` or `ollama-local` |

1. **A cloud model runs under `--local-only`.** ollama's library lists `gpt-oss:120b-cloud` and
   `gpt-oss:20b-cloud` (READ 5). Neither matches, so both count as local: under `--local-only` the
   script runs them. Since the library lists them as cloud models, the change would go to ollama.com
   (not run here: that would send a prompt from the maintainer's account).
2. **A pulled model counts as cloud.** `gpt-oss:120b`, the setup guide's model for 96 GB+ machines
   (`setup-guide.md:223`), matches `:120b`: it is refused under `--local-only`, and outside it it counts
   as a cloud reviewer and skips the window check. Scenario 22 of `test_failed_tier_report.sh` pins both
   as KNOWN WRONG.

## The change

1. **Name rule.** Take the part after the last `/` (so a registry port, as in
   `localhost:5000/team/point-cloud`, is not read as a tag). The model is cloud when that part ends in
   `:cloud`, or has a tag that ends in `-cloud` (`*:*-cloud`). The size endings go. So `x:cloud`,
   `gpt-oss:120b-cloud` and `data:point-cloud` are cloud; `gpt-oss:120b`, `point-cloud` (no tag) and
   `localhost:5000/team/point-cloud` are local. The comment above the function is rewritten: it goes by
   the name only, and it no longer claims to match ollama-review's `grep -v ':cloud$'`.
2. **Routing follows the rule, with no code change of its own.** Line 1645 already asks the classifier.
   A `:cloud` name still goes to ollama.com with `:cloud` cut off. A `-cloud` name now goes there
   unchanged (ollama.com answered `gpt-oss:120b-cloud`, READ 6, in a call without streaming; the
   script streams, and a streamed call by that name was not tried: if ollama.com refused it, the seat
   would fail with ollama.com's error, not pass). A size name now goes to `OLLAMA_HOST`, where before it
   went to ollama.com.
3. Auto-detect (line 613) is unchanged: it picks only `:cloud` names from `ollama list`, which the rule
   calls cloud.

What `--local-only` promises after this: it refuses a model by its name. A cloud model under a name
without either ending still runs (see the BUGLOG row). A local name not on the machine is downloaded
first, as `ollama run` does for any such name today (READ 6); the download sends nothing of the change,
but it is a network call, so the docs name it. The docs say all this in plain words.

## Tests

In `test_failed_tier_report.sh`, through the script's own entry point (`run`). Model names are built at
runtime, because `check_model_agnostic.sh` matches the common shapes.

- Scenario 22 flips on purpose, for each of `:120b`, `:405b` and `:480b`: under `--local-only` it runs
  (exit 0, labelled `ollama-local`, the window checked); outside it, it is a sanity pass
  (`ollama-local NOT COUNTED`); over the API it goes to `OLLAMA_HOST`, with its name unchanged. Putting
  any one size ending back fails its cases.
- A `*:*-cloud` name: under `--local-only`, refused with exit 2 and the cloud-tag message, with no
  `ollama-ran` mark and no `curl-argv-any` mark (the stub CLI never ran, and the stub curl was never
  called, for any endpoint). Outside it, labelled
  `ollama-cloud` and counted; over the API it goes to `https://ollama.com/api/chat` with the name
  unchanged. Dropping the `-cloud` arm fails these.
- `point-cloud` (no tag) and `localhost:5000/team/point-cloud` under `--local-only` run as local;
  `data:point-cloud` and `localhost:5000/team/data:point-cloud` are refused. Matching on the whole name
  instead of the last part fails the second.
- The existing `:cloud` cases (scenario 8, `api`) stay as they are.

## Docs

- `SKILL.md:125` (what `--local-only` refuses): "a model whose name marks it as cloud (it ends in
  `:cloud`, or its tag ends in `-cloud`); the script goes by the name, not by what ollama knows of the
  model, and a model not on the machine is downloaded first".
- `references/rationale.md:169-171`: the same, in its words.
- The usage header (`independent_review.sh:190-194`): a `-cloud` tag goes to ollama.com as it is.
- `references/setup-guide.md:323` (the no-CLI line): a tag ending `-cloud` works too, sent as it is;
  name it in `OLLAMA_MODEL`, since auto-detect finds only `:cloud` names. The RAM table
  (`setup-guide.md:223`) lists local models, which never count for the gate; it stays.
  The auto-detect lines (`setup-guide.md:321`, `onboarding.md:145`) stay as they are: auto-detect still
  picks only `:cloud`.

## BUGLOG

- The row of 2026-12-02 on `is_cloud_ollama_tag` closes as fixed in the PR.
- B-TAGCLASS in `OPEN-FINDINGS-independent-review.md` stays open, narrowed: the size endings are gone and
  scenario 22 no longer pins a wrong result, but locality still comes from the name, not ollama's
  metadata.
- New row (deferred, the maintainer agreed to the small fix first on 2026-12-03): under `--local-only`,
  ask the local ollama about the model before it runs (`/api/tags`, where `remote_model` and
  `remote_host` mark a cloud model, READ 2, 6, 8), and refuse a remote or missing model. That needs
  ollama's host and port rule (READ 7 and 8; today the script's API call turns a bare `localhost` in
  `OLLAMA_HOST` into `http://localhost`, port 80, at `independent_review.sh:1648-1649`, where ollama's
  own client reaches 11434) and the list of ollama versions it was tested on; the maintainer chose to refuse an
  untested version, on 2026-12-03, if this check is built. Not checked: `ollama create` from a cloud
  model under a plain name (`ollama cp` of one is refused, READ 6). The existing `/api/chat` and
  `/api/ps` calls to the local daemon pass no `--noproxy`, so a set `http_proxy` without a matching
  `NO_PROXY` may send the change through the proxy (not checked). Notes from the larger plan's last
  review that apply to that build: a refusal test asserts nothing ran and nothing was sent; a stub mode
  where `/api/tags` alone fails; continue only on the reader's "local" answer.
- New row for the next release notes: `-cloud` models count as cloud (name them in `OLLAMA_MODEL`;
  auto-detect still finds only `:cloud`), so `--local-only` refuses them and
  over the HTTP API they go to ollama.com unchanged; a pulled `gpt-oss:120b` (or any `:405b`, `:480b`)
  counts as local, and over the API it goes to the local ollama, so a cloud session names the cloud model
  `…-cloud`; a local model whose tag ends in `-cloud` (`data:point-cloud`) is now taken for a cloud model.

## Review

One PLAN round, Codex and GLM 5.3, to check the cut. Attack this one thing: **can the new rule let a
model run under `--local-only` that today's rule refuses, and does that send a review off the machine?**
(Today's rule refuses the three size endings; the new rule does not. Is any model with such a name a
cloud model that ollama runs remotely?) Then a DIFF gate at High, both seats.
