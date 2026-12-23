# DIFF review: Keystatic GitHub mode on a Worker (2026-12-23)

Gate `20261223T110605Z-84695`, High depth (the change tells owners how to handle secrets and
deploys): Codex at config effort plus GLM 5.3 on melious every round, fresh-eyes (Opus) in rounds
1 to 3, a final full read (Sonnet), then a Codex wording pass. Evidence: the 2026-12-23 test record
(hub `handover-editing/TEST.md`) plus READs of the test checkout, sent with `--evidence` every
round. No round found a BUG. 5 rounds plus the final read and the wording pass, 31 findings (14 RISK, 17 NIT), 893,023 tokens logged.

| Round | Seat | Tokens | Findings | Outcome |
|---|---|---|---|---|
| 1 | Codex | 42,753 | 3 RISK (deploy config, CI timing, workerd) | 2 refuted by READ (dry run uses `dist/server/wrangler.json`; CI ended after the edit was live), 1 fixed |
| 1 | GLM | 23,443 | 1 RISK, 3 NIT | RISK refuted (same READ), NITs 1 fixed, 2 refuted (`includes('dev')` matches a whole argv element) |
| 1 | fresh-eyes | 159,945 | 3 RISK (stale version pins, pre-push and ship untested, analytics under workerd), 5 NIT | all fixed; workerd narrowed to "not checked" |
| 2 | Codex | 38,249 | RISK: "a save reaches only the preview" assumes saves to `main` | fixed |
| 2 | GLM | 24,001 | RISK: "by default the default branch" unsupported; NIT: mechanism claim on v14 | RISK refuted by READ of Keystatic's `RedirectToBranch`; NIT narrowed |
| 2 | fresh-eyes | 146,800 | 3 NIT (more v15 leftovers, `./dist` vs `dist/client`, punctuation) | fixed |
| 3 | Codex | 32,800 | RISK: the Not-tested line still predicted a two-stage save | cut (below) |
| 3 | GLM | 19,815 | RISK: BUGLOG row 1 still said an edit cannot go live | cut (below); first run failed with HTTP 503 and was re-run |
| 3 | fresh-eyes | 119,356 | the same two RISKs, NIT line length | cut; NIT fixed |
| 4 | Codex | 30,140 | none | — |
| 4 | GLM | 20,269 | 2 NIT (reflow, "default two-stage") | fixed |
| final read | Sonnet | 164,716 | RISK: the default-icon refusal never fires with the adapter; RISK: the build copies secrets into `dist/server/.dev.vars`, which a Pages upload of `dist` could publish; NIT `deploy:live` | all fixed (Workers only; both named in BUGLOG) |
| 5 | Codex | 29,421 | none | — |
| 5 | GLM | 21,025 | NIT: the `.assetsignore` reason | fixed |
| wording pass | Codex | 20,290 | RISK: "the secrets file is outside it" unsupported | refuted by a throwaway build with made-up secrets: the three secret values appear only in `dist/server/.dev.vars`; only the public app slug reaches `dist/client` |

Rounds 4 and 5 were earned: round 4 by `save-branch-claim` (it came back in round 3 after its round 2
fix), so its fix was a cut: the skill no longer predicts what a save does on a two-stage site, it
says GitHub mode was tested only single-stage and must not be offered there. Round 5 by the final
read's `secrets-in-dist` and `build-marker-scope` RISKs.

Not checked by any seat, and said so in the skill: a two-stage site, a ruleset requiring pull
requests, a second editor, Keystatic Cloud, a site on Cloudflare Pages, whether the v15 leftovers
break `npm run check`, analytics under the adapter's workerd prerender.
