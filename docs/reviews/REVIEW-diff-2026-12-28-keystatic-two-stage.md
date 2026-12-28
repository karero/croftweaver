# DIFF review: Keystatic's browser editor offered on a two-stage site

Base `907df8bf` (the reviewed head of karero/croftweaver#707, which this branch contains) · depth: High
(the change covers branch protection and `ship.sh`, which deploys) · verdict: CLEAN, follow-ups below ·
gate `20261228T154648Z-82547`.
Authority: the branch and worktree were created by this session, which also opens the pull request.

| Round | Head | Artifact | Seats | seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | `c06080ae` | full | Codex gpt-6.1-sol (CLI 0.179.0, config effort, read-only) | 57, 49,197 | consolidated: 3/1/6 |
| 1 | `c06080ae` | full | GLM 5.3 on melious (HTTP API) | 326, 62,389 | |
| 1 | `c06080ae` | full | fresh-eyes (Sonnet) | 408, 213,720 | |
| 2 | `80a39a41` | delta since `c06080ae` | Codex · GLM · fresh-eyes | 59, 45,827 · 104, 33,144 · 158, 196,512 | 0/0/5 |
| final read | `50e20eeb` | full | fresh-eyes (Opus) | 161, 227,723 | 0/2/4 |
| 3 | `40057b82` | delta since `80a39a41` | Codex · GLM | 57, 44,313 · 179, 48,730 | 0/4/2 raised, 1 RISK confirmed |
| 4 | `ea5d4d09` | delta since `40057b82` | Codex · GLM | 40, 34,275 · 54, 26,661 | 0/1/0 raised, refuted |

Evidence sent every round: the live-test results note, with the test site's repository, host and app
names replaced; the ruleset the test ran, as GitHub returned it; the refused ship's log; excerpts of
GitHub's documentation; the test and mutation runs. Later rounds added the plan's decision paragraph,
the ruleset read-back run on a real repository, and the `PUT` entry of GitHub's REST page.

**GLM's round 2 answer was rejected by the script's format check** (its line reads `melious FAILED
(output is not a review)`). The answer was a full review with a verdict on each earlier finding, so this
session counted it by hand: one NIT.

| id | Sev | Source | Round | Finding | Status |
|---|---|---|---|---|---|
| F1 | BUG | Codex, fresh-eyes | 1 | setup step 7 and the checks note said a save goes live, false on two stages | fixed |
| F2 | BUG | fresh-eyes | 1 | the new two-stage heading swallowed the setup steps | fixed: "Setting it up" heading |
| F3 | BUG | fresh-eyes | 1 | a `website-team-setup` eval still called "Restrict updates" untested | fixed |
| F4 | RISK | fresh-eyes | 1 | nothing required a rule against deleting `production` | fixed: the deletion and force-push rule is required too |
| F5 | NIT | fresh-eyes | 1 | no test failed when the rule arm matched any "rule violations" | fixed: case `bypassfail`, seen failing on that mutation |
| F6 | NIT | fresh-eyes | 1 | a redundant clause on rule order | fixed |
| F7 | NIT | fresh-eyes | 1 | the new subsection split the table from its "Skipped on purpose" paragraph | fixed |
| F8 | NIT | fresh-eyes | 1 | the bypass is for every repository admin, not only the owner | fixed |
| F9 | NIT | GLM | 1 | a fixture comment contradicted its `type` field | fixed |
| F10 | NIT | GLM | 1 | the ruleset listing is not paginated | follow-up: a page holds more rulesets than the kit makes |
| G1 | NIT | GLM, fresh-eyes | 2 | an unwrapped line | fixed |
| N1-N4 | NIT | fresh-eyes | 2 | one rule read back; `git pull` missing; release-notes row named one rule; "until merged" on two stages | fixed |
| R1 | RISK | final read | - | two stages: `wrangler secret put` before the live Worker had code, an order never run | fixed: variable, publish, secrets; said to be untried from the start |
| R2 | RISK | final read | - | the owner heard what was untested only after the work | fixed |
| N5-N8 | NIT | final read | - | `PUBLISHING.md` lacked two ship messages; "any editor can publish"; no step for an existing ruleset; wrapping | fixed |
| S1 | RISK | GLM | 3 | the new step 6 said "commit and push", refused where `main` is protected | fixed: the command is gone |
| S2 | RISK | GLM | 3 | `PUT` of a ruleset by id shown nowhere | refuted: GitHub's REST page lists `PUT /repos/{owner}/{repo}/rulesets/{ruleset_id}` |
| S3 | RISK | GLM | 3 | `PUBLISHING.md`'s heading may differ from `ship.sh`'s message | refuted: see S3-proof |
| S4 | RISK | GLM | 3 | the release-notes row's claim about the diverged message unshown | refuted: `ship.sh:773`, asserted at `check_ship_push.sh:483` |
| T1, T2 | NIT | GLM | 3 | a long line; the read-back had no `id` | fixed; no command split across lines |
| U1 | RISK | GLM | 4 | S3's refutation showed no line of `PUBLISHING.md` | refuted: see S3-proof; checked by this session and by the session manager |

S3-proof, both pairs at `ea5d4d09`:
- `skills/new-website/templates/astro/scripts/ship.sh:1121` `✗ GitHub refused the push: a rule on the branch does not allow it.`
- `skills/new-website/templates/PUBLISHING.md:294` `"GitHub refused the push: a rule on the branch does not allow it"?`
- `skills/new-website/templates/astro/scripts/ship.sh:771` `✗ Publish blocked — 'production' has commits that 'main' doesn't have.`
- `skills/new-website/templates/PUBLISHING.md:290` `"Publish blocked — 'production' has commits that 'main' doesn't have"?`

UNVERIFIABLE entries: asked mainly for live records of GitHub, Cloudflare and Keystatic behaviour. One,
from the final read, led to R1; no other was confirmed. The test site is deleted, so the rest rest on the
results note.

Not tested: a second person's account refused; the `POST` that creates the rule; a ship with both
`production` rules set; a two-stage site set up from the start. The passing-push line "Bypassed rule
violations" comes from the results note, not from a full capture.

Waivers and deferrals: none (no BUG was deferred and no RISK or NIT waived).
Follow-ups:
- F10 (NIT): the ruleset listing is not paginated. No change: one page holds more rulesets than the kit makes.

Notes:
- Round 4 was earned by S1 (`setup-publish`) and approved by the session manager; no fifth round.
- Fresh-eyes was not run in rounds 3 and 4: no BUG in the round before.
- The wording pass over what changed after round 4 is recorded in the pull request's comment.
- Logged tokens through round 4 and the final read: 785,979, plus round 2's fresh-eyes (196,512, logged
  as 0 before its figures arrived), not counting the fixes or this session's own work.
