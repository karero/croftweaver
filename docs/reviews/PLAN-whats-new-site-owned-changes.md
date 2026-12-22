# Plan: whats-new says when a site-owned template file changed in the kit

2026-12-19. Closes the BUGLOG row of 2026-12-17 on `whats-new.sh` and `generate_og_cards.py`.
This is the plan after round 1 of its review (Codex, GLM 5.3, a fresh-eyes pass).

## What

When the template test report (`scripts/whats-new.sh <site>`, its "Template tests" part) finds that
a file on a short list of site-owned template files was **modified** in the kit since the site's tests
baseline, it prints one line for that file and the `git log --oneline` lines of the change:

`  <kit path> — changed in the kit, not compared: merge by hand`

It never reads the site's copy, so the line is the same whatever the site did to its file. A site
with no `tests/` folder gets no report, as today: the function is reached only with one.

## Why

0.41 changed `generate_og_cards.py` (#682: a long title shrinks until it clears the footer; a card
that cannot stops). Every site edits that file's BRAND block and PAGES entries, so it is in
`SITE_OWNED`, and `whats-new.sh` reads only `TEMPLATE_TRACKED`. A site's update check therefore
never said the file changed. Only the release notes reach an owner, and they promise the fix without
saying the site must take it by hand. The 0.41 site syncs found this.

## Which files (the maintainer's call)

The maintainer chose A on 2026-12-22 ("Card script only (Recommended)").

Commits that touched each `SITE_OWNED` file in the kit's history (`git log --oneline -- <file>`,
2026-12-19): `package.json` 36, `generate_og_cards.py` 11, `astro.config.mjs` 7, `.gitignore` 6,
`positioning.md` 6, `brand.md` 5, `wrangler.jsonc` 2, `orphan-exempt.txt` 1.

- **A (recommended): `generate_og_cards.py` only.** The row names it. It is the one file that is
  code the kit improves and every site copies, so a kit fix reaches a site only if the owner merges
  it. Every other `SITE_OWNED` file is config values (`package.json`, `astro.config.mjs`,
  `wrangler.jsonc`) or a file the site starts from and then fills in or adds to as it goes (`brand.md` and
  `positioning.md` become the site's BRAND.md and POSITIONING.md; `.gitignore`) or keeps its own
  list (`orphan-exempt.txt`), where a kit change rarely applies, or it fires on dependency bumps. A
  one-line list in the script, `SITE_OWNED_REPORTED`, holds it; adding a file later is one word.
  Judgment: that the other files are noise.
- **B: every `SITE_OWNED` file but `package.json`.** More coverage (a `wrangler.jsonc` or
  `astro.config.mjs` change is named), at up to six extra lines on the first report of a site with an
  old baseline, some with no site path to merge into.
- **C: all of them.** `package.json` would add a line to most releases' reports, each telling the
  owner to merge dependencies by hand, which Dependabot does.

Under A, `package.json` stays unreported as it is today (its `scripts` and `engines.node` can change
too; that blind spot is not new).

## How

In `process_tests_stamp` (`scripts/whats-new.sh`):

1. Next to `changed`, read `owned_changed` as `git diff --name-only --diff-filter=M "$base" HEAD --
   $SITE_OWNED_REPORTED`. A failed `git` in either read (`changed` too) returns 1, as the function
   does for an unusable baseline, so a failed read is never "Up to date". Only modified files count: a file added after the baseline is one the site never had
   and a deleted one has nothing to merge.
2. "Up to date" is printed only when `changed` and `owned_changed` are both empty. Its sentence
   names the files this report compares, not "site-owned files", since `package.json` is not one.
3. The heading for `changed` is printed only when `changed` is not empty; the loop, MISSING and import
   parts print nothing when it is empty, and the `_helpers.ts` note reads `changed`. A second block follows them when
   `owned_changed` is not empty: a heading ("Files your site edits by design changed in the kit — NOT
   compared; merge by hand if you want the change:"), one line per file, then the log lines of its change, read as `git log --oneline "$base..HEAD" -- <file>`.
4. The final example (`git diff <base> HEAD -- <first path>`) takes the first path of `changed`,
   else of `owned_changed`; the `--stamp-tests` advice is printed once, for either list.
5. The function returns 2 (a report, not an error: the whole run exits 0, as it does for a changed
   tracked file) whenever either list is not empty.
6. Comments: the one above `SITE_OWNED` in `whats-new.sh` ("nothing above reads it") says where the
   one report is. As built, the line in `scripts/check_template_coverage.sh` stays: `SITE_OWNED` itself
   is still read by nothing in `whats-new.sh`, so it is still true. The coverage guard is unchanged.

`write_tests_stamp` reads only `TEMPLATE_TRACKED`; moving the baseline with `--stamp-tests` clears
the owned report. The release notes' promise is outside this change.

## How it is tested

In `scripts/test_whats_new.sh`, which copies `whats-new.sh` into a throwaway kit repo and runs it as a
site owner does (the production entry), asserting the run exits 0. `generate_og_cards.py` goes into
the fixture's base commit and a later one changes it; the add and delete cases build their own
base and later pair, the file absent at the base or at HEAD.

Cases that fail with the change reverted:
- only `generate_og_cards.py` modified: the report names it with "not compared", shows the later
  commit's subject as a log line and not the base commit's (the range is `$base..HEAD`), prints no "Up to date", and its example `git diff` line names that
  file, not a bare `--`;
- the real `SITE_OWNED_REPORTED` is not empty (an empty list would drop the pathspec and report
  every modified file), and every entry of it (read out of the real script, as the existing last
  case does for `TEMPLATE_TRACKED`) is in `SITE_OWNED`, exists in this checkout, and is named by the
  report when modified, so a mistyped entry is caught;
- a tracked file and `generate_og_cards.py` both modified: the tracked block is printed before the
  owned block (compared by `grep -n` line numbers), and the `--stamp-tests` advice once;

Cases that already pass before the change and pin its limits (they fail if the list or the filter is
widened by mistake):
- the SUITE-VERSION fallback baseline with `generate_og_cards.py` modified: the advice is not printed
  twice;
- only `package.json` modified: "Up to date" (it pins the package exclusion; widening the list to
  another file passes it, which the plan does not claim);
- `generate_og_cards.py` added after the baseline (not in the base commit), and in another case
  deleted: no "merge by hand" line either time, which is what `--diff-filter=M` is for;
- the baseline moved with `--stamp-tests`: the next report is "Up to date".

One more compares two saved outputs (`cmp`) of runs whose sites differ only in their copy of
`generate_og_cards.py`: site edits do not change the report. It cannot show the script never reads
the site's file, and the plan claims no more than that. Before round 1 of the code review, each
discriminating case is run once against the unchanged script and the failure recorded.
