# Plan: three small guards for 0.44

One script that copies the skills into a new site, one clear stop when Playwright's browser is
missing, and one CI check for a leftover folder that stops Wrangler. Each part stands alone.

| # | Step | State | Evidence |
|---|------|-------|----------|
| 1 | This plan | ✅ written 2026-12-30 | this file |
| 2 | Plan review gate (Normal depth) | ✅ 3 rounds and a full read, no BUG open | `REVIEW-plan-2026-12-30-kit-044-guards.md` |
| 3 | The maintainer's go to build | ✅ 2026-12-30 | |
| 4 | Pull request A: part 1 | ✅ merged 2026-12-30, #717 | scenarios 1.1–1.6: `scripts/test_whats_new_removed_skill.sh`, `scripts/tests/test_antigravity_release_test.py` |
| 5 | Pull request B: parts 2 and 3 | ✅ merged 2026-12-30, #716 | scenarios 2.1–2.3: the `template-tests` job `playwright`, `skills/new-website/scripts/tests/browser-ready.test.mjs`; 3.1: the same job and `scripts/test_keystatic_github.sh` |

**No red team.** Nothing here touches a server, user data, a login, permissions, money or a
schema. Part 1's script deletes only inside a temporary folder it made itself. The refresh
deletes one more folder, from the skill copy it has just replaced.

**If one part has to go, drop part 2.** Its bug is rated low, and Playwright's own output already
names an install command, once per failed test. Part 1 is the largest, but it mends sites that come
out incomplete. Part 3 is one short CI step and one line in a test.

"Run" below means run by hand on 2026-12-30 on a Mac, against `origin/main` at `8c7be33e`
(Playwright 1.66.1, Wrangler 4.177.0). Everything else is a proposal.

## Part 1: one script copies the skills

### What and why

`skills/new-website/SKILL.md` §3 step 3 holds a `cp -RL` command with 29 skill names, and four
more lines for the optional skills. The assistant retypes it. In the 0.42 Antigravity test it
left out `website-qa`, and nothing noticed (`docs/BUGLOG.md`, 2026-12-23). The same step, and
`scripts/whats-new.sh --refresh`, give every site `website-motion/tests`, which are the toolkit's
own tests (2026-12-17).

### How

**The script** is `skills/new-website/scripts/copy-skills.sh`, about 40 lines of bash that runs on
macOS's bash 3.2. SKILL.md calls it once:

```bash
# Add at the end the optional skills the interview chose: keystatic-setup, astro-i18n-setup,
# website-contact-form, website-hero-carousel.
bash "$SKILLS_ROOT"/new-website/scripts/copy-skills.sh "$PROJECT_SKILLS_DIR"
```

- It holds three lists: `ALWAYS` (the 29), `OPTIONAL` (the four) and `LEFT_BEHIND`
  (`website-brand-kit/scripts/tests website-motion/tests`).
- It copies from the folder two levels above itself, as the path is written, with links not
  resolved: `make install` links each skill on its own, so the other skills sit beside the link.
- It copies each skill into a temporary folder inside the destination, removes the left-behind
  folder there, then moves the skill into place. A copy that stops half-way is never mistaken for
  a skill.
- A skill already in the site is kept and named, never overwritten. So a second run finishes a
  first one that failed, and does not undo an owner's edit. It also keeps the test folder in a copy
  an older release made; the next refresh of that skill removes it.
- It exits 1 and names each skill that is not in the site at the end, and each one that is a link
  or has no `SKILL.md`. It compares each name it is given with the four optional ones, one by
  one, and refuses any other before it copies anything. On success it says how many of the skills asked for are in place.

**Finding the suite** stays step 0's job in SKILL.md, which already sets `SKILLS_ROOT` for every
install: `make install`'s links, the zip, Codex and Antigravity folders, and both plugins. The
script lies inside a skill, so each of those installs carries it. The Claude plugin installs from
the `stable` branch, which holds the whole tree; the `directory` branch holds only pointer files
and needs nothing.

**The left-behind list is written twice,** in the script and in `whats-new.sh`, as the same line,
and a test compares the two. One shared file would be tidier, but 15 test sandboxes copy
`whats-new.sh` alone and would all have to change. `whats-new.sh` today handles one path. It
names that path in three git calls (`:(exclude)`) and in the removal after a refresh; each of the
four then goes through the whole list.

**Files that change**

| File | Change |
|---|---|
| `skills/new-website/SKILL.md` | the call above replaces the `cp` block, the four optional lines and the check for links; the text on what each skill is for stays, without the word "twenty-nine"; the stamp step stays. The description's "full copy list in §3" names the script |
| `skills/keystatic-setup/SKILL.md`, `skills/astro-i18n-setup/SKILL.md` | three mentions of new-website's "§3 copy list" name the script's optional list |
| `scripts/whats-new.sh` | the two-path list, and its comment |
| `scripts/antigravity_release_test.py` and its test | reads the names and the left-behind list from the script; for an older release given with `--since` it still reads the `cp` block. SKILL.md no longer has an `rm`, so the tool no longer excuses a leftover folder when Antigravity refused the `rm`: `refused_rm()` goes with its tests, its stub scenarios, its capture (`agy-1.5.25-export-cd-rm-refused.ndjson`) and that file's entry in the fixtures' README |
| `scripts/test_whats_new_removed_skill.sh`, section 10 | runs the new call as SKILL.md writes it. It reads `LEFT_BEHIND` as one path today; with two, `test ! -e` on the whole line would always pass, so it checks that the list has both entries and then each folder |
| `skills/website-motion/SKILL.md` | two sentences name test files a site will no longer have; they say "the toolkit's own test" instead |
| `README.md` ("One folder never reaches a site") | two folders |
| `docs/WHAT-THE-SKILLS-RUN.md`, `new-website` | names the script; "29 skills" becomes "the skills a site keeps", so there is no count to go stale |
| `scripts/test_mktemp_guard.sh`, `scripts/check_cdpath_safe.sh` | each guard fails on a shell script it does not know. The new one goes in the first's `EXEMPT` ("set -e ends it on a failed mktemp") and in the second's `NOT_RUN` (with no argument it only prints its usage) |
| `scripts/package.sh` | the script joins `REQUIRED`, beside new-website's SKILL.md, which now depends on it |

**Run:** a scratch copy of this script, 38 lines, against `origin/main`'s skills. With each skill a
link it copied 29, none of them a link; `diff -rq` of all 29 against the source showed only the two
test folders missing. From a plain tree, into a path with a space, with two optional names: 31. With
`website-qa` taken out of the install: exit 1, naming it; put back and run again: exit 0, 29.
With `keystatic` for `keystatic-setup`, or two names quoted as one: exit 2, nothing copied.

**Not checked:** whether Antigravity runs the script under the release test's settings, which
deny the `rm` command. The script has an `rm` inside, which Antigravity may or may not look at. The
next full Antigravity run shows it. If it refuses, skills are missing and that run fails.

**Checked later on 2026-12-30:** it ran (A4 in part A's DIFF review record).

### Scenarios

- **1.1** A new site gets all 29 skills, and the optional ones asked for, from any install.
- **1.2** The install lacks a skill: the step fails and names it.
- **1.3** The assistant types an optional name wrong: refused, with the four valid names.
- **1.4** The step is run again after a failure: it adds what is missing and keeps the rest.
- **1.5** `website-motion/tests` and `website-brand-kit/scripts/tests` are in no copy the script makes
  and in none that a refresh replaces. A change inside those two alone is not reported as an update.
- **1.6** The assistant ignores the script and types its own `cp`: the release test still fails,
  on a missing skill or on leftover test files.

### Tests

All in `scripts/test_whats_new_removed_skill.sh`, unless named. It runs in `make check` and in CI.

| Test | Without the guard |
|---|---|
| The call, taken from SKILL.md and run through an install of links, leaves every name in `ALWAYS` as a real folder with a `SKILL.md`; with the four optional names, those too | a wrong path in SKILL.md, or a listed skill that no longer exists, reaches the next new site |
| The same call with `website-qa` removed from the install exits 1 and names it | the 0.42 bug again: a site lacks a skill and nothing says so |
| A link in the destination exits 1; a wrong optional name, and two names quoted as one, exit 2 and copy nothing | the site's repository holds a link into one person's computer; a site goes without the Keystatic skill its owner chose |
| A second run after a failure completes the set and leaves an edited `SKILL.md` as it was | a retry overwrites an owner's edit |
| The two `LEFT_BEHIND` lines are equal; both folders are absent after a copy and after a refresh; a change inside either alone is not reported, also for a skill the site pins with its own baseline (that is a git call of its own, and no test checks the left-behind folders through it today) | a refresh brings back what the scaffold left out, or tells owners to refresh for nothing. **Run** in a scratch suite: with only that call left unconverted, a pinned `website-motion` is reported, and the case without a pin stays green. The test that makes the removal fail stays as it is: both folders go through the same loop |
| No `.md` file in the copied `website-motion` names `fixture.spec.ts` or `motion-fixture` | one of these two mentions comes back. It does not find a mention in other words, or in the skill's scripts |
| `scripts/tests/test_antigravity_release_test.py`: names come from the script; a missing skill fails; leftover test files fail; an older release's block is still read | the release test passes a site that is incomplete |

### Rollback and existing sites

Revert the pull request: SKILL.md gets its block back, and sites already made are not affected.
An existing site has nothing to do. Its next `--refresh` of `website-motion`, which the report
will list because its SKILL.md changed, drops the test folder.

**Left out:** three other copied skills carry toolkit tests too (`internal-link-audit` 336 KB,
`website-launch-check` 128 KB, `website-new-page` 48 KB, each in `scripts/tests`). The bug row
names `website-motion` only; the builder adds a row for these. Also left out: a check that every
new skill is in one of the lists. Forgetting one is as possible as it is today.

## Part 2: stop once when Playwright's browser is missing

### What and why

Without the browser, the starter's `npm run verify` fails once per test (`docs/BUGLOG.md`,
2026-12-30). **Run,** with `PLAYWRIGHT_BROWSERS_PATH` set to an empty folder: exit 1, 1,115 lines,
73 launch errors, each with Playwright's advice to run `npx playwright install`, which fetches every
browser and not just the one the site uses.

### How

A new file, `templates/astro/tests/_browser-ready.ts`, about 15 lines, and one line in
`playwright.config.ts`: `globalSetup: './tests/_browser-ready.ts'`. Playwright runs it once,
before the first test. It starts Chromium with the config's own launch options and closes it. If
that fails with Playwright's "Executable doesn't exist", it stops the run:

> Playwright's browser is not installed on this computer, so no test ran. Run this once, then try
> again: npx playwright install chromium

- **It asks Playwright, not a list of paths.** The config's `hasHeadlessShell` looks for the
  browser by folder name, and earlier rows record how such names go wrong. This is the launch the
  tests make, with the same options.
- **A working fallback passes,** because the launch options already hold the fallback browser.
- **Any other launch error is let through,** such as a missing Linux library: the tests then fail
  with that error, as today.
- **It looks at the first project only,** which is the one the starter has. If a site has made that
  one Firefox or WebKit, the check returns at once.
- **It sits in the test config, not in `verify.mjs`,** so it covers `npm test`, `npm run verify`,
  the pre-push hook and the owner's CI in one place.
- Playwright starts the web server first, so the site is built before the stop. That costs a few
  seconds on the starter.

`scripts/test_served_build.sh` runs the config in a small site of its own, on purpose without a
browser, so its derived config sets `globalSetup: undefined` beside `webServer: undefined`.
`scripts/antigravity_release_test.py` adds the new file to those that must equal the template's, and
the made-up template in its test gets the file too. The starter's `README.md` lists its `tests/`
files by name: one more. `whats-new.sh` changes its line for the config (below).
`AGENTS.md` and `SETUP.md` already give the install command, which also installs the headless shell
(**run:** `npx playwright install --dry-run chromium` lists both).

**Run,** with a scratch copy of the file:

| Case | Result |
|---|---|
| no browser | exit 1 and no test ran: the message, then Playwright's few lines on where it was thrown; the same with `CI=1` |
| browser there | tests pass; one more launch and close takes 0.17 to 0.31 s |
| pinned browser missing, fallback there, a spec that opens pages | tests pass |
| no browser, first project Firefox, a spec that opens no page | passes: the check stays out |
| no browser, `globalSetup: undefined`, the same spec | passes |
| the browser file is there but exits at once | Playwright's own errors, no advice to install |
| the new config line without the new file | exit 1: `Cannot find module './tests/_browser-ready.ts'` |

### Scenarios

- **2.1** No browser: `npm run verify`, `npm test` and a push each stop with that message, and no
  test runs.
- **2.2** The pinned browser, or only a working fallback: everything runs as before.
- **2.3** The browser is there but cannot start: Playwright's own error, not advice to install.

### Tests

| Test | Without the guard |
|---|---|
| A `template-tests` step, in the job `playwright` after the suite: `npm test` with an empty browser folder and `SITE_TEST_CLOUD_BROWSERS` naming a folder that is not there must exit non-zero, print the install command, and hold no test failure | the owner again gets one launch error per test |
| A new `skills/new-website/scripts/tests/browser-ready.test.mjs`, on the shipped config without its web server. The pinned browser is missing and a fallback is there (its browser file a small script that starts the real one; with a link instead, the specs that open a page failed when run): a spec that opens a page passes | the check stops people whose fallback works, as in cloud sessions |
| The same file: a browser that exists but exits at once gives Playwright's error and not the install command | owners are told to install a browser they have |
| The same file: no Chromium and a first project of Firefox: a spec that opens no page passes | a site that tests with Firefox is told to install Chromium |

The new test file needs an installed browser, so it runs after the job's "Install Playwright
browser" step; `playwright-config.test.mjs` runs before that step. The check knows a
missing browser by Playwright's words, "Executable doesn't exist". If an update changes them, the
first test goes red in that update's pull request.

The first test uses `npm test` because that is the command `verify.mjs` and the hook run;
`scripts/test_verify.sh` already covers how they pass its failure on.

### Rollback and existing sites

Revert the pull request. A site that took it removes the config line and the file. An existing
site has nothing to do; to have the check, it takes `playwright.config.ts` and
`tests/_browser-ready.ts` **together**. `whats-new.sh` already tracks both
paths; its line for the config will say "take it together with `tests/_browser-ready.ts`". A site
that takes only the config gets the loud error above.

## Part 3: CI fails if a build leaves a `.cloudflare/` folder

### What and why

The bug row (`docs/BUGLOG.md`, 2026-11-18) asks for two things in CI: a successful
`wrangler deploy --dry-run` of the starter, and a failure when the build leaves a `.cloudflare/`
folder. **The first is there since 2026-12-28.** `scripts/test_keystatic_github.sh` ends by taking
Keystatic off again, builds the starter as plain files and requires the dry run to pass. It is a job
of `template-tests.yml`, runs when the starter's files change, a Wrangler update included, and
counts for the required check `template-tests-ok`. The CI run on `58e1c150` (0.43, 2026-12-28)
printed "ok   removed: a deploy takes files only".

**The second is missing, and the dry run does not cover it.** **Run,** on a real new site (created
as SKILL.md says, icons made, built), with an empty home folder and no token:

| Command | `.cloudflare/` absent | a file in `.cloudflare/output/v1/` |
|---|---|---|
| `wrangler deploy --dry-run` | exit 0, "Read 21 files from the assets directory" | **exit 0, the same words** |
| `wrangler deploy` | stops for want of a token | exit 1: "Cloudflare Build Output was found at `.cloudflare/output`" |
| `wrangler preview` | stops for want of a token | exit 1, the same error |

So an update that makes the build write that folder would pass CI and stop owners at their next
publish.

### How

One step in `template-tests.yml`, job `playwright`, straight after "Run template test suite",
which has just built the site:

```yaml
- name: The build left no .cloudflare folder
  run: |
    if [ ! -d dist ]; then echo "::error::no dist folder: this step must follow the suite's build, in the same folder"; exit 1; fi
    if [ -e .cloudflare ]; then echo "::error::the build left a .cloudflare folder; wrangler deploy and wrangler preview can refuse to run beside it"; exit 1; fi
```

The first line makes the step fail in a folder without a `dist/`; without it, the check would pass there.

And in `scripts/test_keystatic_github.sh`:

- One line after `npm run verify`, beside "there is no dist/server": the same check on a site with
  Keystatic's GitHub mode. That site is built by Cloudflare's own Astro adapter, which the starter
  does not have, and its dry run passes beside the folder too. **Run,** in a scratch copy of that
  test: no folder after the build today; with a file put there, the line fails and the dry run passes.
- One comment line at the last dry run: it is also CI's only check that Wrangler accepts the starter
  as plain files, so it must not go when that test is trimmed.

A second dry run in this step would cost a second or so and add little: the same Wrangler, and a
`wrangler.jsonc` that test has edited and put back.

**What CI still does not show:** login, the upload, anything Cloudflare checks on its side, and
`wrangler preview`, which has no `--dry-run` (**run:** it exits 1 with its usage text).

### Scenarios

- **3.1** An update makes the build of the starter, or of a site with Keystatic's GitHub mode, write
  `.cloudflare/`: its pull request is red, with the reason.
- **3.2** A Wrangler update rejects the starter's config: red, from the dry run that is there today.
- **3.3** Nothing changed: green, no secret used.

### Tests

The step is itself the test, so the builder shows that it can fail, and quotes the output in the pull
request: in a built starter with `.cloudflare/output/v1/` holding a file (must exit 1), in one without
(must exit 0), and in a folder with no `dist/` (must exit 1). **Run** as a scratch script: 1, 0, 1.
The Keystatic line is shown to fail the same way, with a file put in the folder. Without the step, the table above is what happens: CI green, owners stopped.

### Rollback and existing sites

Remove the step and the Keystatic line. Both live in the toolkit's CI only, so existing
sites have nothing to do.

## Building it

Two pull requests, so that either can be reverted alone: A is part 1, B is parts 2 and 3. Each
closes its rows in `docs/BUGLOG.md` (the 2026-11-18 row names both the dry run that was there and
the new step) and adds a row there for the release notes. Another change for
0.44 is under way at the same time; the builder starts from `main` after it has merged, or
confirms first that the two share no file.
