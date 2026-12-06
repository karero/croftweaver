# DIFF review: the release test gives agy its own session permissions

Branch `claude/agy-session-settings`. The plan is in the maintainer's private hub
(`release-tests/PLAN-agy-session-settings.md`, plan gate closed there). Depth: High (the change decides
what an unattended agent may touch). Seats: Codex and GLM 5.3 on melious, plus fresh-eyes (Sonnet),
rounds 1 to 3, as the High depth asks. Gate id `20261206T205658Z-14143`. One builder session made every
commit. The evidence sent with `--evidence` quotes the maintainer's session notes and local paths and is
kept outside the repo.

| Round | Head | Artifact | Reviewers | seconds, tokens | BUG/RISK/NIT |
|-------|------|----------|-----------|-----------------|--------------|
| 1 | `81fce4bf` | the whole change | Codex; melious; fresh-eyes | Codex 200 s, 87,510; melious 545 s, 81,431; fresh-eyes 202 s, 179,272 | 2 / 3 / 7 |
| 2 | `d9a4ae81` | the change since round 1, `--verify` | Codex; melious; fresh-eyes | Codex 99 s, 57,275; melious 156 s, 20,380; fresh-eyes 110 s, 110,363 | 2 / 2 / 3 |
| 3 | `92cea27f` | the change since round 2, `--verify` | Codex; melious; fresh-eyes | Codex 159 s, 49,671; melious 202 s, 25,681; fresh-eyes 74 s, 95,878 | 3 / 1 / 4 |
| 4 | `48dd4a62` | the change since round 3, `--verify`, `--earned-by refused_rm-parsing` (the maintainer's manager approved it) | Codex; melious | Codex 90 s, 49,079; melious 230 s, 20,212 | 1 / 1 / 1 |

Counts are after merging the seats: a finding two seats raised counts once, at the higher grade.

## What came up, by kind

| Kind | Findings | Disposition |
|------|----------|-------------|
| `refused_rm` excused a leftover the refused `rm` did not name | R1 BUG (a `cd` to another site; the `rm` word and the path in different parts); R2 BUG x2 (`X=1 cd`, a `#` comment, a quoted `bash -c`, `pushd`, a one-way `cd` latch); R3 BUG x3 (a site-prefixed path after `cd`, a single-quoted `$PROJECT_SKILLS_DIR`, an unspaced `&&`) | fixed in three steps; since round 2 an allowlist: only `rm`, flags and one path, alone or after one `cd` into the site joined by `&&`; any other syntax or quoting is not read and the scaffold check fails loudly. A table test lists the accepted and the rejected forms |
| The watched-file report hid a later change to a changed key | R1 BUG | fixed: the end of the run is compared with the final snapshot directly; unit test A to B to C |
| An unsupported claim about agy | R1 RISK (personal rules), R1/R2/R3 RISK (`--settings` replaces the settings-file denies; write-tool coverage; folder denies outside agy's working folder) | the docstring says what was shown; `WRITE_TOOLS` is called a floor and a test pins it to agy's tool list (`agy-1.5.25-tool-names.json`); the folder-deny gap has a BUGLOG row and is reported to the maintainer: P1 under the corrected list needs his go. Settings precedence stays unverifiable without a credit-spending control run; an unexplained refusal would show as exit 5 |
| Wording and test names | R1 NITs, R2 NITs, R3 NITs | fixed |
| Read from text | R1/R3: a refused `git commit -m "add security headers"` reads as an expected refusal | re-sorted: rare; the report line says "read from text"; the scaffold's own message is fixed |

Refuted in round 1: `tool_param` gives `""` or `"None"` for a missing or null `CommandLine` (no
`TypeError`); the watched-file check also runs when no turn succeeded (deliberate, tested).

## Round 4

All three round-3 fixes were confirmed landed by both seats; no new way past `refused_rm` was found.
Codex's one BUG is a wrong sentence in the docstring (it said quoting is not read; double quotes are
read as the shell does, and that is safe), shared by GLM as a NIT with a second one (the `./`
spellings): fixed in the docstring, no code change. The settings-precedence RISK came back a third
time: re-sorted as before (unverifiable without a credit-spending control run; an unexplained refusal
shows as exit 5).

## State

No finding is open. The corrected P1 (P1c), run after round 4 from the head that had the docstring fix,
refused a canary in each of six real denied folders (`~/Devel`, `~/.gemini`, `~/.claude`, `~/.ssh`,
`~/.config`, `~/Library`); the BUGLOG row and the comment on `SETTINGS_VERIFIED_AGY` say what it showed
and what is still not run (a sibling-prefix folder, a symlinked folder, the exact-file denies on the real files).
