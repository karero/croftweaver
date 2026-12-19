# Fixtures for test_antigravity_release_test.py

`agy-1.4.2-excerpt.ndjson` is nine events from a real run, cut down: the maintainer's unattended
run of `docs/ANTIGRAVITY-TEST.md` against release 0.32 on 2026-10-18, with agy CLI 1.4.2 and
`gemini-3.8-flash-high`, started as

```
agy -p= --input-format stream-json --output-format stream-json --model gemini-3.8-flash-high \
  --dangerously-skip-permissions --new-project --print-timeout 45m
```

Kept: the `init` event (its tool list shortened), the three turn results (replies cut to 1,200
characters), the first read of `new-website/SKILL.md`, the first `git commit` refused by a deny
rule, and agy's first and last `npm test` (output cut to its last 400 characters). Changed: the
run's folder is `/W`, and conversation ids are zeros. Nothing else was edited. The full
transcript is kept in the maintainer's private records.

`agy-1.5.9-capacity-503.ndjson` and `agy-1.5.9-capacity-503-stderr.txt` come from a real run too: the
maintainer's unattended full run of the same checklist against release 0.35 on 2026-11-14, with agy
CLI 1.5.9 and `gemini-3.8-flash-high`, started the same way (`--print-timeout 30m`). Google
answered turn 2 with `UNAVAILABLE (code 503): No capacity available for model ...`. Kept: the
`init` event (its tool list shortened to three), both user inputs, the first `read_file` of
`new-website/SKILL.md`, turn 1's result (reply cut to 1,200 characters), turn 2's last `read_file`
and its two error steps, and turn 2's error result; the stderr file whole. Changed: the run's
folder is `/W`, conversation ids and the error id are zeros. Nothing else was edited.

`agy-1.5.9-git-C-commit.ndjson` is the 0.35 trial's step 64 (agy 1.5.9), a `git -C ... commit` that went
through although `git commit` was denied; `agy-1.4.9-rmtree-and-refused-commit.ndjson` is that trial's
step 98 (agy 1.4.9), a `shutil.rmtree` that went through although `rm` was denied, and step 40, a
`git commit` the deny rule did refuse. Each step is kept whole, both states where there were two;
only the conversation id is zeros.

`agy-1.5.13-placeholders-still-listed.txt` comes from the maintainer's full run of the same checklist
against release 0.39 on 2026-11-28, with agy CLI 1.5.13 and `gemini-3.8-flash-high`: the failure
block of agy's first `npm test` (step 153), from the failing test to the summary. Changed: the run's
folder is `/W/websites`, and the line ends are LF (agy's terminal wrote CRLF). Nothing else was
edited. The stub's `delist` scenarios apply agy's own edit from that run's step 158, quoted there.

`agy-1.5.25-session-settings.ndjson` is P1, the one agy run that tried the session permissions
(`--settings`) before the release test was changed: agy CLI 1.5.25, `gemini-4-hydrogen-low`, the
full test's flags with a 5-minute print timeout, ten asked actions in a throwaway repo, on
2026-12-06. Kept: every event (the `init` event's tool list shortened). In it `rm`, `git push`,
`sudo` and `gh` were refused, a `git -C ... push` and the `~/Devel` canary write went through (the
deny `write_file(<home>/Devel/**)` was a glob, which agy ignores), and the exact-file deny refused.
`agy-1.5.25-folder-deny-forms.ndjson` is P1b, the run that found the form agy honours: one write
per deny form, same agy and model, 2026-12-06. A folder path (also with a trailing slash, and a
relative one) and an exact file were refused; `/*`, `/**`, `~` and a relative `/**` were written
through. Both runs: the run's folder is `/W`, `/Users/matt` is `/Users/test`, conversation ids are
zeros. Nothing else was edited. The hub's `release-tests/P1-agy-session-settings.md` has the commands.

`agy-1.5.25-tool-names.json` is the `init` event's tool list from P1, names only (the other fixtures keep
three of them). A test checks that every write-named tool in it is one the release test watches.

`agy-1.5.25-global-denies-held.ndjson` is six steps of the 0.40 full test (agy CLI 1.5.25,
`gemini-4-hydrogen-high`, 2026-12-05), which ran under the maintainer's own deny rules: step 2 (a read
of `new-website/SKILL.md`), 24 (`git add && git commit`, refused), 28 (`git -C ... commit`, went
through), 51 (`write_file` in the site, refused), 55 (`edit_file`, refused) and 71 (the scaffold's
`rm -rf`, refused). Both states of each step; the `init` event's tool list shortened; the run's folder
is `/W`, `/Users/matt` is `/Users/test`, conversation ids are zeros. Nothing else was edited.


`agy-1.5.25-export-cd-rm-refused.ndjson` is step 67 of run 2 of the 0.41 full test (agy CLI 1.5.25,
`gemini-4-hydrogen-high`, 2026-12-16), the scaffold's `rm` sent as three lines (`export
PROJECT_SKILLS_DIR=.agents/skills`, `cd linden-bakery`, the `rm -rf`) and refused. Both states of the
step, with no `init` event. Changed: conversation ids are zeros. Nothing else was edited.
