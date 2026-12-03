# DIFF review: which ollama models count as cloud, by name (2026-12-03)

Base `f13185c4`. The change: `is_cloud_ollama_tag` calls a model cloud when the part of its name after the last
`/` ends in `:cloud` or has a tag ending in `-cloud`; the `:120b`, `:405b` and `:480b` endings go. Routing, gate
eligibility, the window check and the label follow, with no code of their own. Scenario 22 of
`test_failed_tier_report.sh` flips on purpose; docs, the BUGLOG rows and B-TAGCLASS follow. Plan:
`SKILL-PLAN-ollama-cloud-classification.md`; measurements and source reads: `EVIDENCE-2026-12-03-ollama-cloud-classification.md`.

**Refuted BUG, a known wrong result new with this change.** Codex (round 2) found that a local model whose tag
ends in `-cloud`, such as `data:point-cloud`, now counts as cloud: outside `--local-only` it satisfies the
cross-model gate and skips the window check. That is true. The manager refuted it on 2026-12-03 (not waived, not
deferred) as a finding against this change, not as a false observation: the result is the rule the maintainer chose,
not a slip in building it, and the finding disputes that rule. The maintainer was told the small fix means "a model counts as a
cloud model when its name ends in :cloud or -cloud", and that `--local-only` still trusts the name, and answered
"Go for small fix". The plan and the release-notes row state this result by example. Auto-detect finds only
`:cloud`, so such a model is reached only when named in `OLLAMA_MODEL`. The deferred `--local-only` row in
`docs/BUGLOG.md` records it, and says the planned metadata check fixes it only if eligibility, the window check
and routing use ollama's answer too.

## Gate

High: Codex and GLM 5.3 on melious each round, with a host fresh-eyes pass logged each round (gate
`20261203T164701Z-87916`). Stopped after round 2 under (a2): round 2's one BUG was refuted, no RISK called for a
behaviour change, and its fixes changed neither the script nor test logic that had let wrong behaviour pass. The
script is unchanged since round 1's fixes (`git diff f8cae7ef efd7cf10 -- …/independent_review.sh` is empty). The
one test fix added a window assertion to the size tags' API runs; with the API window check switched off, eight
older API tests already failed (mutation `nowin`), so no wrong behaviour had been passing. No round 3.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| Plan (cut), head `8ac47645` | Codex, GLM | 1 / 3 / 3 | port 80 for a bare `localhost` (refuted); "nothing sent" not shown; streamed `-cloud` untested; size names' new promise; three docs and test points |
| 1, head `66c230c8` | Codex, GLM | 0 / 4 / 2 | streamed `-cloud` untested (twice); the `-cloud` arm's source; the refusal test's "nothing sent" half could not fail; `make check` on the head; `:cloud` called a tag ending |
| 1 | fresh-eyes (Sonnet) | 0 / 1 / 5, 2 notes | the same "nothing sent" half; "downloaded first" is the CLI's; base line numbers; the release-notes row; onboarding's cloud definition; case; ollama-review |
| 2, head `f8cae7ef` | Codex, GLM | 1 / 3 / 2 | `data:point-cloud` (refuted, above); streamed `-cloud`; "answered without streaming" unsupported (refuted: READ 6); the `--noproxy` gap; the size tags' API window; `make check` |
| 2 | fresh-eyes (Sonnet) | 0 / 0 / 2 | the CLI refusal's "nothing sent" half; ptc3/ptc4 curl marks |
| Wording pass, head `efd7cf10` | Codex | refused | the delta held test lines, so it was re-gated whole |
| Re-gate at full scope | Codex | 0 / 1 / 0 | "this check would fix that too" was more than the planned check does |
| Final full read | Opus subagent | 0 / 1 / 5 | B-TAGCLASS no longer met point 5's third condition; five NITs |
| Closing commit, head `704067ea`, full scope | Codex | 1 / 1 / 0 | both repeat earlier findings: `data:point-cloud` (refuted, above) and the streamed `-cloud` call (left untested) |

The final full read was first run on the ollama-cloud seat; it failed ("output is not a review": ollama is not
signed in on this Mac) and an Opus subagent new to the diff read it instead.

## How each was settled

- Plan BUG (GLM), port 80: refuted. The row is about the script's own call, `independent_review.sh:1648-1649`:
  `url="${OLLAMA_HOST:-127.0.0.1:11434}"`, then `http://` is put in front of a bare host, so `localhost` goes to
  port 80. The row cites those lines.
- Streamed `-cloud` request untested (plan, rounds 1 and 2): left untested on the manager's word (no call on the
  maintainer's account). `setup-guide.md` says ollama.com answered such a name without streaming, and the
  streamed request was not tried.
- The refusal test's "nothing sent" half (round 1): fixed. `apicloudlo1` and `apicloudlo2` run with no CLI on PATH
  under `--local-only` and assert exit 2 and no `curl-argv-any`; `dashcloudapi` asserts that mark exists after a
  run that called curl. Mutation `noguard` fails all of them.
- The `-cloud` arm's source (round 1): refuted, READ 5 (ollama's library lists `gpt-oss:20b-cloud` and `:120b-cloud`).
- "Answered without streaming" unsupported (round 2): refuted, READ 6.
- The `--noproxy` gap (round 2): refuted as not introduced; the sentence on what `--local-only` keeps local is
  unchanged. The gap is in the deferred row.
- `make check` on the head (rounds 1, 2): run on `66c230c8`, and again before the push.
- Docs NITs (rationale, "downloaded first", line numbers, release notes, onboarding): fixed.
- Case sensitivity: rare (names are typed lower-case); in the deferred row.
- The size tags' API window (round 2): fixed, `[ -e curl-ps ]`.
- ptc3/ptc4 curl marks: not done; they run the CLI path, where curl is never called.
- Re-gate RISK: fixed; the row now says the check fixes it only if eligibility, the window check and routing use
  ollama's answer too.
- Full-read RISK, B-TAGCLASS: fixed. Its KNOWN WRONG test went with the size arms, so `OPEN-FINDINGS` now says it
  is open and not deferred since 2026-12-03; a later DIFF gate that raises it must fix it or pin it again.
- Full-read NITs: fixed (the stale comment in `check_model_agnostic.sh`, the plan's status line and its false
  "splitting at the first `/`" sentence, a `dashcloud` check that the configured model ran, and BUGLOG row 13
  names the PR).
- ollama-review, the personal skill outside this repo, still lists by `:cloud$` and names a `:480b` model as cloud:
  reported to the maintainer.

## Tests

`test_failed_tier_report.sh`: exit 0 on every head. Mutations, each in a git-archive copy: `size`, `dash`,
`whole`, `noguard` and `nowin` each fail the cases named above; each copy also fails the same 28 `content` checks,
which an unchanged copy fails too (they read files outside the skill folder). `check_model_agnostic.sh`,
`check_buglog_rows.sh` and `check_clean.sh` pass.

## Tokens

Plan gate, before the cut (four rounds and a fresh-eyes pass): 916,169. Cut-plan round: 84,080. DIFF round 1:
79,932 plus fresh-eyes 145,107. Round 2: 84,455 plus fresh-eyes 117,382. Wording pass 43,839, re-gate 45,299,
final full read 174,254, the closing commit's read 105,000. DIFF gate in all: 795,268; with the plan: 1,795,517.
