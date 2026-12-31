# PLAN review: a start for owners who already have a website (2026-12-31)

Plan: `SKILL-PLAN-existing-website-start.md`. Normal depth: the plan changes text that steers an
assistant and one test; the kit itself touches no login, user data, DNS or account. Seats: Codex
(gpt-6.1-sol) and GLM 5.3 (melious) every round, fresh-eyes (a Sonnet subagent that did not write the
plan) in round 1. Gate `20261231T084752Z-76836`. A final full read by an Opus subagent new
to the plan ran beside round 3.

**Verdict: no BUG open. Not re-verified:** the fixes of round 3 and of the full read were checked by the
author against the files, and no reviewer has read them. By the gate's own rules they earn a round 4;
this session was told to stop after round 3, so that round is the manager's or the maintainer's call.

| Round | Head | Reviewer | BUG / RISK / NIT | Tokens (seconds) |
|---|---|---|---|---|
| 1 | `962ae5c0` | Codex | 2 / 5 / 1 | 117,587 (242) |
| 1 | `962ae5c0` | GLM 5.3 | 0 / 2 / 5 | 23,661 (126) |
| 1 | `962ae5c0` | fresh-eyes | 4 / 7 / 5 | 198,061 (131) |
| 2 | `d5d4bb64` | Codex | 1 / 2 / 0 | 110,185 (225) |
| 2 | `d5d4bb64` | GLM 5.3 | 0 / 1 / 1 | 31,862 (155) |
| 3 | `dcd9f1e1` | Codex | 1 / 0 / 0 | 49,075 (63) |
| 3 | `dcd9f1e1` | GLM 5.3 | 0 / 2 / 3 | 33,810 (165) |
| full read | `dcd9f1e1` | Opus | 1 / 4 / 6 | 182,562 (156) |

Total logged: 746,803 tokens, without the author's own work.

## Findings

C = Codex, G = GLM, F = fresh-eyes. READ n = an entry of the evidence file the seats got.

### Round 1

BUG

- R1-01 (F) step 7 at 10c cannot run, the first deploy comes later. FIXED: step 7 sits in SKILL.md section 4, after the first deploy, before the domain moves; --site named.
- R1-02 (F; C as RISK) the old plan was cleared for cancellation although the mailbox or the domain registration may belong to it, and let-go pages were not saved. FIXED: five conditions in "Step 9 in full"; originals of every listed page saved; message point 3; scenario S8.
- R1-03 (F) SETUP.md has no Python install step for a Mac. FIXED: first of the four rules.
- R1-04 (C, F) description lengths wrong. FIXED: 798 and 882.
- R1-05 (C; G as NIT) "six questions stays true" contradicts an added question. FIXED: "one opening question, then six"; the public page changes on release day.

RISK

- R1-06 (C, F) rest_api false also describes a WordPress site with a blocked API. FIXED: rule 2 and T4 apply only with no trace of WordPress; other gaps stay.
- R1-07 (F) the steps and the cancel rule are not in the site's own repository. FIXED: "The steps travel with the site"; S6 run twice.
- R1-08 (C) a skipped step 2 passes unnoticed. FIXED: README list, unticked steps are before-launch items (T4); the remaining limit is stated under Risks.
- R1-09 (F) hand-written redirect lines collide with make_redirects.py; a wildcard is lost on a rerun. FIXED: fourth rule.
- R1-10 (F) check_move cannot tell which host answered. FIXED: step 9, /build.txt first.
- R1-11 (F) S6 and S5 did not decide. FIXED: all eight must pass. Red team still not run: the kit changes no DNS, account, mail or data; reason in the plan.
- R1-12 (C) S7 judged by transcript. FIXED: the built page is compared by file.
- R1-13 (C) redirect measurement on another Wrangler version. FIXED: repeated on 4.177.0, READ 5; "not tested on a deployed site" added.
- R1-14 (G) form of the 42 lines not shown. FIXED: READ 8; T7 asserts no wildcard and none for kept or dropped pages.
- R1-15 (G) the 13 linked pages not shown. FIXED: READ 9.
- R1-16 (F) can a domain registered at Wix use other nameservers? REFUTED: READ 10, Wix's own help. Step 8 links the page with the details.

NIT

- R1-17 T7 credited with little (F), missing branches (G). FIXED: its limits are stated.
- R1-18 "S1 guards" (F). FIXED. R1-19 a crash also exits 1 (F). FIXED: inventory.json must exist. R1-20 agy test (F). FIXED: named. R1-21 "exist and are tested" (F). FIXED. R1-22 repeated length check (C). FIXED.
- R1-23 (G) 100 + 52 = 152, not 151. REFUTED: Wrangler's own count of remaining lines, printed again the same on 4.177.0; the 151 are counted with grep. The statuses carry the claim.
- R1-24 (G) exit code absent from READ 1, gallery figures not shown. The exit code follows from the code (wp_inventory.py main: 0 if complete else 1) and T7 pins it. The gallery figures stay as reported, not re-checked; no step rests on them.

### Round 2 (C 1 BUG, 2 RISK; G 1 RISK, 1 NIT)

BUG

- R2-01 (C) an open step 6 blocks the launch of a site with a new domain, where the plan excludes step 6. FIXED: a step can be "not applicable: new domain"; T4 respects it; S5 runs on to the launch check; no all-clear to cancel in that case.

RISK

- R2-02 (C) empty detection fields do not prove that a site is not WordPress (`wp_inventory.py:686` needs one attribute order). FIXED: the owner must have named the system (message point 5), and the inventory must show no trace; "I don't know" leaves the gap open.
- R2-03 (C) `inventory.json` is written before a possible crash, which also ends with 1. FIXED: only output with the line "INCOMPLETE:" counts; `main` prints it after all three files.
- R2-04 (G) a rerun of step 6 deletes a wildcard line added by hand. FIXED: fourth rule: noted in the README's section, added again after every run; step 7 names `urls.csv` and `moves.csv`.

NIT

- R2-05 (G) T7 does not test the refusal to write over a foreign `_redirects`. REFUTED: `tests/test_make_redirects.py:442-450` does; the plan now says so.

### Round 3 and the full read (O = Opus full read)

BUG

- R3-01 (C; O as RISK) with a new domain, `relaunch.md` §2 still demands a redirect line for every moved page, so the launch stays blocked. Second return of the kind "new domain" (R2-01). FIXED by a cut: a new domain gets none of the nine steps and is recorded as "replaces: none"; T4's exemption is gone; S5 renames a page.
- R3-02 (O) "every other gap is a real one" contradicts `wordpress-inspector`, "Read the result", which settles a tried address that shows a web page. FIXED: third rule and T4 refer to that text.

RISK

- R3-03 (O) nothing holds the record before the README section exists. FIXED: it starts in the old-site folder at step 1.
- R3-04 (O) the rule that `moves.csv` is the only source of redirects does not travel, while `website-new-page` and `AGENTS.md` say the opposite. FIXED: part of the move record; valid until launch.
- R3-05 (O) the waiting time has no length, and no cold run tests it. FIXED: seven days, date recorded, S9. The number is a judgment; the registries' two days (`.com`) and one day (`.de`) were read with `dig`.
- R3-06 (G) nothing shows that a plain text list is accepted. REFUTED: `check_move.py:85-104` reads one address per line; the text is now cited in the plan.
- R3-07 (G) T7 does not test the "INCOMPLETE:" line. FIXED: T7 asserts it, with all three files.

NIT (all fixed): new paths before the clean addresses are settled; which preview; exit 2 becomes 1 in the command; three more texts for T5 and T8; "none" against "no line"; page count of the trial; the wildcard note's place; T3's length. "Keep" with a new domain fell away with R3-01.

UNVERIFIABLE, and still so: whether saved HTML of a Wix or Squarespace gallery holds all its photos (step 3 now has it checked on the owner's own site); the order of redirect lines on a deployed site; the architects' history, which is private.
