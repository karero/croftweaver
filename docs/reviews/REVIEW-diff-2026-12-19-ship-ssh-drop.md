# DIFF review: ship.sh names a dropped SSH connection and sets keepalives (2026-12-19)

Base `8ecd317e` (origin/main). High depth: the change edits the script that publishes a site, a
deploy script (the skill's High row). Codex and GLM 5.3 on melious every round (REVIEW-RULES); the
host's fresh-eyes pass (a Sonnet subagent that did not write the change) in rounds 1 and 3; round 2's
was skipped by REVIEW-RULES (no BUG in round 1) and logged NOT-COUNTED. Round 4 is past 3 and was
earned by round 3's BUG (kind `classifier-gating`).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 1 / 0 | comments stated GitHub's idle close and the keepalive effect as fact |
| 1 | GLM 5.3 | 0 / 0 / 3 | no test for the `GIT_SSH` half of the guard; a long comment; a stale BUGLOG sentence |
| 1 | fresh-eyes | 0 / 1 / 4 | `Connection reset by` after a passed gate was retried as a blip; the keepalive give-up line was not named |
| 2 | Codex | 0 / 0 / 2 | a still-long comment line; the "part-way through the upload" message |
| 2 | GLM 5.3 | 1 / 1 / 1 | the keepalive give-up line sat in the unconditional dropped pattern, so before the gate it lost its retry; its wording was unsupported |
| 3 | Codex | 0 / 1 / 0 | the same wording claim, still read from `strings` only |
| 3 | GLM 5.3 | 1 / 0 / 1 | the closed-by-remote line had the same unconditional placement |
| 3 | fresh-eyes | 0 / 0 / 1 | a push with no hook that dies mid-transfer reads as unreachable (accepted) |
| 4 | Codex | 0 / 1 / 0 | the same wording claim (settled afterwards by a real capture) |
| 4 | GLM 5.3 | 0 / 0 / 2 | the evidence's mutation record named a stale set of cases |

Tokens (Codex, GLM): round 1 48,112 and 25,930; round 2 37,277 and 27,599; round 3 47,707 and 39,300;
round 4 50,609 and 14,584. Fresh-eyes 125,291 (round 1) and 113,413 (round 3).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | fresh-eyes | `Connection reset by` after a passed gate was classified `unreachable`: a second gate, then "nothing was published" | fixed: after a passed gate any network line is `dropped`; test `resetaftergate` |
| F1-02 | RISK | Codex | comments stated the idle close and the keepalive effect as facts | fixed: "probably", "not traced", "should" |
| F1-03 | NIT | fresh-eyes, GLM | `GIT_SSH` half of the guard untested | fixed: case `ownsshprog` |
| F1-04 | NIT | fresh-eyes | a command-line `ServerAliveInterval` beats `~/.ssh/config` | fixed: said in the comment |
| F1-05 | NIT | fresh-eyes, Codex | "part-way through the upload" in the message and in `templates/PUBLISHING.md` | not changed: PUBLISHING.md is a tracked template, so an edit flags every site; the "may or may not have completed" half is right |
| F1-06 | NIT | GLM | the BUGLOG row keeps its "Fix to weigh" sentence beside Status fixed | not changed: fixed rows keep their text in this file |
| F2-01 | BUG | GLM | `Timeout, server <host> not responding.` unconditional in the dropped pattern: before the gate nothing was sent, yet it lost the retry | fixed: it is a network line, so after a passed gate it is `dropped`, before one `unreachable`; test `keepalivebefore` |
| F2-02 | RISK | GLM, Codex | the wording of that line had no support | fixed: a real capture (below), used as the test line |
| F3-01 | BUG | GLM | the closed-by-remote line had the same placement | fixed: moved the same way; case `closedbefore`; the owner-command cases carry the passed-gate line |
| F3-02 | NIT | fresh-eyes | a push with no hook that dies mid-transfer reads as unreachable | accepted: sites ship with the hook, and worktree mode requires it |
| F4-01 | NIT | GLM | the evidence's mutation record named a stale set of cases | fixed: rerun on the final head (below) |

## Why, and what is not verified

`git push` opens the SSH connection and runs the pre-push gate (minutes) only after the remote's
refs arrive, so the connection probably sits idle meanwhile. Twice on 2026-12-19 the gate passed and
git printed only `Connection to ssh.github.com closed by remote host.`; nothing was published, and
the script said it could not name the reason. The script now reads that line, and ssh's own
keepalive give-up, as a dropped connection after a passed gate, and sets
`ssh -o ServerAliveInterval=15 -o ServerAliveCountMax=8` for the push unless the owner set
`GIT_SSH_COMMAND`, `GIT_SSH` or `core.sshCommand`.

Chosen over running the gate before `git push`: that would run the gate outside the push, and
worktree mode relies on the commit's own hook running for exactly that push. One environment
variable is smaller. **Not verified:** that keepalives stop GitHub closing the connection: the
incident's third run changed two things at once, and only the next real ship shows it.

## Tests

- `SHIP_TEST_TTY=1 bash tests/check_ship_push.sh` on the final head: 104 publish outcomes, exit 0.
- Mutation on the final head (the two ssh lines removed from `looks_like_network_failure`): cases
  `closedbyremote`, `ownsshenv`, `ownsshprog`, `ownsshcfg`, `keepalivegaveup`, `keepalivebefore` and
  `closedbefore` fail.
- Real captures: `strings` of OpenSSH_10.5p1 holds both format strings. A keepalive give-up was
  captured with OpenSSH_10.5p1 on 2026-12-19 (`ssh -o ServerAliveInterval=1 -o ServerAliveCountMax=2`
  to a throwaway local sshd whose processes were stopped): stderr `Timeout, server localhost not
  responding.`, exit 255; the test fixture is that line. The closed-by-remote line is quoted from the
  BUGLOG row of the incident, not captured.
- `make check` on the final head: exit 0 (recorded below).

Recorded: `make check` on head `e2d04209`: exit 0.
