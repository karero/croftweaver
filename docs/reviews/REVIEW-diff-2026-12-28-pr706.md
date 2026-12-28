# DIFF review — karero/croftweaver#706 — Keystatic GitHub mode: the site stays in `dist/`, tested in CI

Base `3581111a` · depth: High (deploy wiring; a guard that keeps server code and secrets out of what is published) ·
verdict: CLEAN at `a55ab3fe` · authority: POST AUTHORITY (this session opened #706), WORKTREE-WRITE and BRANCH-COMMIT
(this session's branch; its brief says to commit the trail).

| Round | Head | Artifact | Reviewers | seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `52134053` | full, base `3581111a`; evidence | Codex 0.179.0 gpt-6.1-sol, read-only, config effort · GLM 5.3 (melious) · fresh-eyes (Claude Sonnet) | 57 s 50,115 · 367 s 60,832 · 464 s 175,263 | 1 / 4 / 6 as raised |
| 2 | `21bab9a1` | delta since `52134053`; evidence | the same three | 78 s 42,335 · 151 s 22,055 · 137 s 153,176 | 0 / 2 / 3 |
| 3 | `048e5928` | delta since `21bab9a1`; evidence | Codex · GLM (no fresh-eyes: no BUG in round 2) | 61 s 22,178 · 243 s 25,938 | 0 / 0 / 1 |
| final full read | `5ccde143` | whole change | Claude Opus, not a seat in any round | 184 s 240,405 | 0 / 1 / 4 |
| re-gate (not a round) | `a55ab3fe` | delta since `048e5928`; evidence | Codex · GLM | 52 s 26,363 · 77 s 11,202 | 0 / 0 / 0 |

Total: 829,862 tokens. Seats: CX Codex, GL GLM, FE fresh-eyes, FR final full read.

| id | Sev | Source | Finding | Status and evidence |
|---|---|---|---|---|
| R1-1 | BUG | CX, FE | BUGLOG said the test shows a save on the production address; it only opened the branch list | fixed `21bab9a1`: the test saves there and asserts the commit; externally re-verified |
| R1-2 | RISK | CX | the guard looked only for `dist/server/entry.mjs` | fixed in part `21bab9a1`, rest under R2-1 |
| R1-3 | RISK | FE | the analytics check linked `node_modules` on every site | fixed `21bab9a1`: only with the adapter installed |
| R1-4 | NIT | GL | `check_ship_push.sh` not in the committed test | fixed `21bab9a1` |
| R1-5 | NIT | FE | the analytics check clears the built Worker | fixed `21bab9a1`: the skill says so, the test asserts it |
| R1-6 | NIT | FE | the test resolves packages before a fixed date | fixed `21bab9a1`: said under "Not tested" |
| R1-7 | RISK | GL | the CI job installs the root's Playwright | refuted: the workflow's default working directory is the starter |
| R1-8 | RISK | GL | a shell script not named `*.sh` escapes the package check | refuted: throwaway `scripts/x-tool` fails it, listed or not |
| R1-9 | NIT | GL | only `picker.cjs` of the fixtures is required | refuted: the zip line names the folder |
| R1-10 | NIT | GL | `working-directory: .` is noise | refuted: it overrides the default |
| R1-11 | NIT | GL | `test_whats_new.sh` runs in no job | refuted: `clean.yml` runs it |
| R2-1 | RISK | CX, GL | with `outDir` below `dist/` the Worker landed in `dist/` | fixed `048e5928`: guards `dist/` too; old wrapper fails the two new cases; externally re-verified |
| R2-2 | RISK | GL | nothing showed the analytics check works without the link | refuted: run on a plain copy of the starter, exit 0 |
| R2-3 | NIT | GL | `whats-new` wording described the starter's copy | fixed `048e5928` |
| R2-4 | NIT | GL | a test label said "anywhere else" | fixed `048e5928` |
| R2-5 | NIT | FE | the on-disk check had been dropped | fixed `048e5928`, with a test case |
| R3-1 | NIT | GL | the guard's message said nothing was kept | fixed `5ccde143`; externally re-verified |
| F-1 | RISK | FR | every test build has `.env`; no run behind "passes on GitHub" | refuted: fresh clone without `.env`: ship-push check, `npm ci`, `check`, `test` (117 passed, 2 skipped), build, dry run all pass |
| F-2 | NIT | FR | removing GitHub mode had no publish step | fixed `a55ab3fe`; externally re-verified |
| F-3 | NIT | FR | an existing site skipped the `git check-ignore` line | fixed `a55ab3fe`; externally re-verified |
| F-4 | NIT | FR | the admin's missing headers were only in BUGLOG | fixed `a55ab3fe`; externally re-verified |
| F-5 | NIT | FR | a comment said Wrangler uploads both folders | fixed `a55ab3fe`; externally re-verified |

Waivers and deferrals: none. Follow-ups: the CI test builds only with `.env` present.

Notes:
- The evidence sent in round 1 said the plan's last two text fixes were never re-checked by a plan reviewer.
- The guard goes beyond the reviewed plan, which checked one path; `keystatic-github.mjs` differs from the plan's copy.
- Not run: a Cloudflare deploy, `npm run deploy:preview` in GitHub mode, a real GitHub App or ruleset, a second
  editor, Cloudflare Pages, Git Bash.
- The re-gate stands in for the wording pass: its delta held one code line (the guard's message).
