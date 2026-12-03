# DIFF review: the ship test shows the repos' state after a real-git setup step fails (2026-12-03)

Base `f13185c4` (origin/main; rounds 1 and 2 read the branch before and after its rebase onto it). The change is in a
template test that is copied into users' sites, so the gate is Normal, not Light (REVIEW-RULES): Codex, plus the host's
fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The script's warning that the
standard pair was not met applies. Every round read the evidence file: the failure injected through the test's real
entry point (a test-only `git` on PATH that deletes the seed's newest commit object before the first push), runs with no
git process and with a failing `ps`, and clean runs on bash 3.2 and bash 5.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 (head `95c177f5`) | Codex | 1 / 0 / 0 | with no git process running, `grep` ended 1 and stopped the EXIT trap: no "Kept" line |
| 1 | fresh-eyes | 1 / 2 / 4 | the same BUG; every user's git command lines in public CI logs; bash 3.2 subshell failures; four wording points |
| 2 (head `dc82e1e0`) | Codex | 1 / 1 / 0 | a failing `ps` still stopped the trap; git's own arguments can hold a secret |
| 3 (head `fe2eaf93`) | Codex | 0 / 1 / 0 | a git whose path holds a space may be left out of the list (re-sorted: rare) |
| Light 1, status cell (head `e40840b3`) | Codex, medium | 1 / 0 / 0 | "is left out" is not always true: the filter reads the path up to its first space |

Tokens and time: Codex 53,685 (128 s), 51,258 (164 s), 57,105 (168 s). Fresh-eyes: 116,996 tokens (235 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| N1-01 | BUG | Codex, fresh-eyes | no matching git process ended the diagnostics 1, and set -e stopped the EXIT trap | fixed: the list ends in awk, which ends 0 with or without a match; then N2-01 |
| F1-02 | RISK | fresh-eyes | `ps -Ao … \| grep '[g]it '` printed every user's command lines, which can hold secrets, into public CI logs | fixed: this user's git programs only; then N2-02 |
| F1-03 | RISK | fresh-eyes | on bash 3.2 a failure inside `( … )` sets no `rg_err`, so no checks print | fixed in the comment; both logged failures were plain statements |
| F1-04 | NIT | fresh-eyes | the BUGLOG status names the branch, which is deleted on merge | fixed: the cell names the PR |
| F1-05 | NIT | fresh-eyes | the C3 wording in row 209 is out of scope, and its quote cannot be checked from the repo | refuted: the maintainer asked for that wording in the same request as this fix; the quote is his answer as the manager session relayed it on 2026-12-03 |
| F1-06 | NIT | fresh-eyes | "what removed it" assumes removal | fixed: "what removed or hid it" |
| F1-07 | NIT | fresh-eyes | a stop between cases shows the previous case's repos | refuted: harmless, the paths are printed |
| N2-01 | BUG | Codex | a failing `ps` (pipefail survives `set +eu`) still stopped the trap | fixed: the trap calls `rg_diagnose \|\| true`; a run with a `ps` that exits 9 keeps the folder and prints its path, both bashes |
| N2-02 | RISK | Codex | this user's git command lines can still hold a header or URL with a secret | fixed: `-o …,comm`, the program without its arguments |
| N3-01 | RISK | Codex | `$4` misses a git whose path holds a space | re-sorted: rare. Git on this Mac sits under `/Applications/Xcode.app`, with no space (not checked: other installs), and a missed row only shortens a diagnostic list; it cannot change a pass or a fail. Noted in the BUGLOG row |

Codex also listed, each round, claims it could not check from the diff: the historic failures' cause (the row keeps it
unknown), the ollama row's runtime facts (row 209, unchanged here except the C3 sentence), and run totals it did not
rerun. No change.

## Tests

- Clean runs of the final file, from a git-archive copy of the template: bash 3.2 and bash 5 each print "96 publish
  outcomes classified correctly … and 542 checks on real git", exit 0, and leave no work folder with a `git` subfolder in the temp folder.
- Injected failure: both bashes print the "Stopped at" line, the seed's "invalid sha1 pointer" fsck lines, the process
  list, and "Kept for a look: <folder>", then exit 1 (the failed push's own status). The same with a `ps` that prints
  nothing, and with a `ps` that fails. The file before N1-01's fix, with no process listed, printed no "Kept" line.
- `make check` on the branch rebased onto `f13185c4`: exit 0. It does not run this test; the pre-push hook and CI do.
- `scripts/check_clean.sh`: OK.

After the trail: the BUGLOG status cell naming #665 got a Light Codex pass (43,859 tokens, 116 s). Its one BUG
(the cell said a git path with a space "is left out"; it may be kept) was fixed in wording, unreviewed.
