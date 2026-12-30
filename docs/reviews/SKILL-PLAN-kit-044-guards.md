# Plan: three small guards for 0.44

One script that copies the skills into a new site, one clear stop when Playwright's browser is
missing, and one CI step that asks Wrangler whether the starter still deploys. Each part stands
alone. Nothing is built.

| # | Step | State | Evidence |
|---|------|-------|----------|
| 1 | This plan | ✅ written 2026-12-30 | this file |
| 2 | Plan review gate (Normal depth) | ⬜ | `REVIEW-plan-2026-12-30-kit-044-guards.md` |
| 3 | The maintainer's go to build | ⬜ | |
| 4 | Pull request A: part 1 | ⬜ | |
| 5 | Pull request B: parts 2 and 3 | ⬜ | |

**No red team.** Nothing here touches a server, user data, a login, permissions, money or a
schema. Part 1's script deletes only inside a temporary folder it made itself. The refresh
deletes one more folder, from the skill copy it has just replaced.

**If one part has to go, drop part 2.** Its bug is rated low, and Playwright's
own output already names an install command, once per failed test. Part 1 is the largest, but it mends sites that come out
incomplete. Part 3 is one CI step.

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
  first one that failed, and does not undo an owner's edit.
- It exits 1 and names each skill that is not in the site at the end, and each one that is a link
  or has no `SKILL.md`. It refuses a name that is not one of the four optional ones before it
  copies anything. On success it prints how many skills are there.

**Finding the suite** stays step 0's job in SKILL.md, which already sets `SKILLS_ROOT` for every
install: `make install`'s links, the zip, Codex and Antigravity folders, and both plugins. The
script lies inside a skill, so each of those installs carries it. The Claude plugin installs from
the `stable` branch, which holds the whole tree; the `directory` branch holds only pointer files
and needs nothing.

**The left-behind list is written twice,** in the script and in `whats-new.sh`, as the same line,
and a test compares the two. One shared file would be tidier, but 15 test sandboxes copy
`whats-new.sh` alone and would all have to change. `whats-new.sh` today handles one path; its
three `:(exclude)` arguments and its removal after a refresh each become a loop over the list.

**Files that change**

| File | Change |
|---|---|
| `skills/new-website/SKILL.md` | the call above replaces the `cp` block, the four optional lines and the check for links; the text on what each skill is for stays, without the word "twenty-nine"; the stamp step stays |
| `scripts/whats-new.sh` | the two-path list, and its comment |
| `scripts/antigravity_release_test.py` and its test | reads the names and the left-behind list from the script; for an older release given with `--since` it still reads the `cp` block. SKILL.md no longer has an `rm`, so the tool no longer excuses a leftover folder when Antigravity refused the `rm`: `refused_rm()` and its tests go |
| `scripts/test_whats_new_removed_skill.sh`, section 10 | runs the new call as SKILL.md writes it |
| `skills/website-motion/SKILL.md` | two sentences name test files a site will no longer have; they say "the toolkit's own test" instead |
| `README.md` ("One folder never reaches a site") | two folders |
| `docs/WHAT-THE-SKILLS-RUN.md`, `new-website` | names the script; "29 skills" becomes "the skills a site keeps", so there is no count to go stale |
| `scripts/test_mktemp_guard.sh` | lists the new script, which calls `mktemp`; the guard fails on one it does not know |

**Run:** a scratch copy of this script, 36 lines, against `origin/main`'s skills. With each skill a
link it copied 29, none of them a link; `diff -rq` against the source showed only the two test
folders missing. From a plain tree, into a path with a space, with two optional names: 31. With
`website-qa` taken out of the install: exit 1, naming it; put back and run again: exit 0, 29.
With `keystatic` for `keystatic-setup`: exit 2, nothing copied.

**Not checked:** whether Antigravity runs the script under the release test's settings, which
deny the `rm` command. The script has an `rm` inside, which Antigravity may or may not look at. The next
full Antigravity run shows it. If it refuses, that run fails and names the missing skills.

### Scenarios

- **1.1** A new site gets all 29 skills, and the optional ones asked for, from any install.
- **1.2** The install lacks a skill: the step fails and names it.
- **1.3** The assistant types an optional name wrong: refused, with the four valid names.
- **1.4** The step is run again after a failure: it adds what is missing and keeps the rest.
- **1.5** Neither a new site nor a refreshed one has the two test folders, and a change inside
  them alone is not reported as an update.
- **1.6** The assistant ignores the script and types its own `cp`: the release test still fails,
  on a missing skill or on a leftover test folder.

### Tests

All in `scripts/test_whats_new_removed_skill.sh`, unless named. It runs in `make check` and in CI.

| Test | Without the guard |
|---|---|
| The call, taken from SKILL.md and run through an install of links, leaves every name in `ALWAYS` as a real folder with a `SKILL.md`; with the four optional names, those too | a wrong path in SKILL.md, or a listed skill that no longer exists, reaches the next new site |
| The same call with `website-qa` removed from the install exits 1 and names it | the 0.42 bug again: a site lacks a skill and nothing says so |
| A link in the destination exits 1; a wrong optional name exits 2 and copies nothing | the site's repository holds a link into one person's computer; a site goes without the Keystatic skill its owner chose |
| A second run after a failure completes the set and leaves an edited `SKILL.md` as it was | a retry overwrites an owner's edit |
| The two `LEFT_BEHIND` lines are equal; both folders are absent after a copy and after a refresh; a change inside either alone is not reported | a refresh brings back what the scaffold left out, or tells owners to refresh for nothing |
| No `.md` file in the copied `website-motion` names `fixture.spec.ts` or `motion-fixture` | a site's assistant is sent to a file that is not there |
| `scripts/tests/test_antigravity_release_test.py`: names come from the script; a missing skill fails; a leftover test folder fails; an older release's block is still read | the release test passes a site that is incomplete |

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
  browser by folder name, and earlier rows record how such names go wrong. A launch cannot
  disagree with the tests: it is the same launch.
- **A working fallback passes,** because the launch options already hold the fallback browser.
- **Any other launch error is let through,** such as a missing Linux library: the tests then fail
  with that error, as today. If a site's first project is not Chromium, the check does nothing.
- **It sits in the test config, not in `verify.mjs`,** so it covers `npm test`, `npm run verify`,
  the pre-push hook and the owner's CI in one place.
- Playwright starts the web server first, so the site is built before the stop. That costs a few
  seconds on the starter.

`scripts/test_served_build.sh` copies the config into a small site of its own and needs the new
file beside it. `AGENTS.md` and `SETUP.md` already give the install command, which also installs
the headless shell (**run:** `npx playwright install --dry-run chromium` lists both).

**Run,** with a scratch copy of the file:

| Case | Result |
|---|---|
| no browser | exit 1 and no test ran: the message, then Playwright's few lines on where it was thrown; the same with `CI=1` |
| browser there | tests pass; the extra launch took 0.23 s |
| pinned browser missing, fallback there | tests pass |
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
| `playwright-config.test.mjs`: with the pinned browser missing and a fallback folder whose browser file is a small script that starts the real one (a link did not work when run), a one-line spec passes through the shipped config (its web server removed) | the check stops people whose fallback works, as in cloud sessions |
| The same file: a browser that exists but exits at once gives Playwright's error and not the install command | owners are told to install a browser they have |

The first test uses `npm test` because that is the command `verify.mjs` and the hook run;
`scripts/test_verify.sh` already covers how they pass its failure on.

### Rollback and existing sites

Revert the pull request. A site that took it removes the config line and the file. An existing
site has nothing to do; to have the check, it takes `playwright.config.ts` and
`tests/_browser-ready.ts` **together**. `whats-new.sh` already tracks both paths. The release note
says "together"; a site that takes only the config gets the loud error above.

## Part 3: CI asks whether Wrangler still deploys the starter

### What and why

Nothing in CI runs a deploy (`docs/BUGLOG.md`, 2026-11-18): `scripts/deploy.sh --dry-run` stops
before Wrangler, and the suite uses `astro preview`. A Wrangler update that rejects the starter's
config would pass CI and reach owners at their first publish.

### How

One step in `template-tests.yml`, job `playwright`, straight after "Run template test suite",
which has just built `dist/`:

```yaml
- name: The built starter still deploys (Wrangler dry run, no login)
  env:
    WRANGLER_SEND_METRICS: 'false'
  run: |
    if [ -e .cloudflare ]; then echo "::error::the build left a .cloudflare folder: wrangler deploy can refuse to run beside it"; exit 1; fi
    npx --no-install wrangler deploy --dry-run
```

It needs no token and no new job. The workflow already runs when the starter's files change, so
a Dependabot update of Wrangler gets it, and the required check `template-tests-ok` covers it.

**Run,** on a real new site (created as SKILL.md says, icons made, built), with an empty home
folder and no token: exit 0, no `.cloudflare` folder, and

```
⛅️ wrangler 4.177.0
✨ Read 21 files from the assets directory …/dist
Total Upload: 0.31 KiB / gzip: 0.22 KiB
No bindings found.
--dry-run: exiting now.
```

**The folder check is needed beside the dry run.** With files in `.cloudflare/output/v1`, the dry
run still exits 0, while a real `wrangler deploy` and `wrangler preview` both stop, before they
ask for a login: "Cloudflare Build Output was found at `.cloudflare/output`".

**What it does not show:** login, the upload, or anything Cloudflare checks on its side. It does
not cover `wrangler preview`, which has no `--dry-run`.

### Scenarios

- **3.1** A Wrangler update rejects the starter's config: its pull request is red.
- **3.2** An Astro update starts writing `.cloudflare/`: red, with the reason.
- **3.3** Nothing changed: green, no secret used.

### Tests

The step is itself the test, so the builder shows that it can fail. In the pull request, quote the
step's own commands run by hand on a built starter:

| Run | Must give | Without the guard |
|---|---|---|
| with `.cloudflare/output/v1/` holding a file | red, from the folder check | the dry run alone stays green, and owners' first deploy stops |
| with `assets.directory` naming a folder that is not there (**run:** exit 1) | red, from Wrangler | a config Wrangler rejects reaches owners |
| unchanged | green | |

### Rollback and existing sites

Remove the step. It lives in the toolkit's CI only, so existing sites have nothing to do.

## Building it

Two pull requests, so that either can be reverted alone: A is part 1, B is parts 2 and 3. Each
closes its rows in `docs/BUGLOG.md` and adds a row there for the release notes. Another change for
0.44 is under way at the same time; the builder starts from `main` after it has merged, or
confirms first that the two share no file.
