# Skill plan: a start for owners who already have a website

> **Status 2026-12-31: built on branch `claude/existing-website-start-db21c7`, not merged.** The
> table below says where it stands. This plan answers the row of
> 2026-10-24 in `docs/BUGLOG.md` ("rebuild an existing website" as a choice at the very start;
> "needs a decision on what the choice does before any text is written").

Update a row, with its evidence, as part of finishing the step.

| Step | State | Evidence |
|---|---|---|
| 0 Plan written | done | this file |
| 1 PLAN gate and red team | done: 4 rounds, a full read and a red team, no BUG open; round 4's fixes not read by a reviewer | `docs/reviews/REVIEW-plan-2026-12-31-existing-website-start.md` |
| 2 The maintainer's go on the reviewed plan | done 2026-12-31: "Build it", typed in the managing session | |
| 3 Texts and the test (tasks T1 to T9) | done | commits `ec7c8eb2` (T9), `26231571` (T1 to T6, docs of T8), and the commit that holds this line (T7, the BUGLOG rows); `make test-wordpress-inventory`: 181 tests, OK |
| 4 Cold runs (section "How it is tested") | done 2026-12-31: all ten pass, S2 after one fix in step 2 | commit `abe71be5` (the fix); each run's result is in the pull request |
| 5 DIFF gate, checks, merge | DIFF gate passed, not merged. Its final full read added two things to the design below: the old site's `www.` or bare name must forward before condition 1 holds, and several address records are counted before anything changes at the old provider | `docs/reviews/REVIEW-diff-2026-12-31-pr724.md` |
| 6 Release notes line | not started | |
| 7 https://croftweaver.com pages updated, the day of the release | not started | |

## The decision

**`new-website` asks one question before its six: do you already have a website that this new one
will replace? A yes adds one short message and nine steps, all built from parts the kit has. A no
adds nothing more.**

No importer, no new script, no change to DNS or to anybody's account.

## Why

The parts of a move exist: the address list, the decisions sheet (`moves.csv`), the redirects and
the check of every old address are scripts with tests; the relaunch comparison and the DNS checklist
are written steps. Nothing in
`new-website` leads to them:

- `wordpress-inspector` is not named in `skills/new-website/SKILL.md`, and its name tells the
  owner of a Wix site it is not for them.
- The first time the kit asks whether the site replaces another is the baseline launch check
  (`skills/website-launch-check/SKILL.md` §0, `replaces`), after the pages are planned.
- https://croftweaver.com/from-wix and https://croftweaver.com/from-wordpress describe the move in
  steps, each with a sentence to say to the assistant. An owner who says only "new website" never
  hears of them.

### What a real move showed

An architects' site was rebuilt with the kit in autumn 2026. The site it replaced ran on Contao; most
of the content came from an unpublished Squarespace draft. Read from that project's history (private):

| What happened | What it asks for |
|---|---|
| The day before the switch, 37 of the 62 addresses in the old sitemap would have ended on "not found" | the address list and the decisions come early, and every address is checked before launch |
| 20 more pages existed that nothing linked to; 17 were saved in time | ask the owner for the old system's own page list; save the originals before the switch |
| The first pass took at most 7 photos per project; the full galleries came later, 269 photos | count photos on both sides, page by page |
| Text sections, headings and the grouping of photos were lost, and restored about a week later | a section table per page |
| The order of projects and the cover photos were guessed wrong several times, then read from the page | read order and covers from the page, never guess |
| Which source was right was settled a day after copying began; 17 projects were then dropped | decide the master source first |
| When the mail records were checked, the old nameservers already refused to answer, so nothing could be compared | save every DNS record before the switch |

Not recorded there: whether the test email was sent, and whether the old hosting was cancelled.
**What this proves:** content from a Squarespace draft can be rebuilt with the kit. **What it does
not:** moving a live Squarespace site's addresses, domain or email.

### What a trial on a public Wix site showed

2026-12-31, from outside, 8 requests by the script and about 20 pages by hand, nothing of the content kept in this repository:

| Step | Result |
|---|---|
| `wp_inventory.py <site>` | 8 requests; 42 different addresses from the sitemap; `urls.csv` written. It ended with exit 1, "INCOMPLETE", for one reason: no WordPress REST API |
| Links on the home page that the sitemap lacks | 13 pages, all answering 200, all marked `noindex`. **The sitemap missed 13 of 55 known pages** |
| A row added to `urls.csv` by hand | `make_redirects.py --draft` takes it into the sheet |
| `make_redirects.py` with sample decisions (14 kept, 21 moved, 7 let go) | 42 redirect lines, exit 0 |
| `check_move.py --moves` against Cloudflare's local server, one kept page left out on purpose | 13 kept, 21 redirected, 7 let go, 1 missing: the page left out |
| The gallery page | 25 image tags, alt text on 9, no heading |

So the scripts work on a site that is not WordPress, given a sitemap. What is missing is the way to
them, and a line that explains the "INCOMPLETE". **The trial did not cover** a deployed host, the
domain, email, or copying content.

A third measurement, on Cloudflare's local server (Wrangler 4.162.0, and again on 4.177.0, the version
the starter pins): with a wildcard line **first** in
`_redirects`, only 100 of 151 rules were applied; with the same line **last**, all 151 were. Not tested on a
deployed site. Cloudflare documents 2,000 static and 100 dynamic rules
(https://developers.cloudflare.com/workers/static-assets/redirects/, read 2026-12-31). `make_redirects.py` writes
static lines only, so its limit of 2,000 stands; a wildcard line somebody adds by hand must go last.

## What the owner sees

### The question

In `skills/new-website/SKILL.md` §1, before question 1. The six questions decide the stack; this one
decides whether the move steps apply. So the text there says "one opening question, then six", and
https://croftweaver.com/start, which says the assistant asks six questions, is changed on the day of
the release.

> Before we start: do you already have a website that this new one will replace? If so, what is its
> address?

| Answer | What happens |
|---|---|
| **No** | Record "replaces: none" with the interview answers. Go to question 1. Say nothing more about it. |
| **There is one, and it stays** (a second site, a subdomain) | The same as no. |
| **Yes, at this address** | Record "replaces: `<address>`". Say the message below. Go to question 1. |
| **Yes, but only checks are wanted, not a new site** | Stop, and point to https://croftweaver.com/established-sites. |

If the owner's first message already answers it ("rebuild my Wix site example.com"), don't ask:
repeat the address and go on.

### The message after a yes

Once, in the owner's language, in plain words, with these six points:

1. Nothing is imported. We rebuild each page, copy its text and pictures across, and compare the
   two.
2. We list every old address, and you decide for each: keep it, move it, or let it go.
3. **Your domain, your email and your old plan stay yours. Keep all three paid and renewing, and
   cancel nothing until I tell you that the last step is done.** Your mailbox or your domain may be
   part of the old plan and would go with it. Change no settings there until I ask you to, shortly
   before launch.
4. A shop, bookings and member log-ins do not come along. Does your site have one? (If yes: stay
   where you are, or choose a separate service for it before moving. The same advice as
   https://croftweaver.com/from-wix.)
5. What is the old site made with (Wix, Squarespace, WordPress, something else)? Are its text and
   photos the right ones, or is there a newer draft or folder?
6. Will the new site keep the same domain?

The answers to 4, 5 and 6 are recorded with the interview answers. A new domain is outside this
version, whole: none of the nine steps below runs. The assistant says so, and says that the old
domain must forward each old address itself, which the new site's redirect file cannot do
(`skills/website-new-page/SKILL.md`, "Moving a page from an old site"). It builds the site as a new
one, uses that section for each page the owner wants to bring, and records "replaces: none (the old
site at `<address>` keeps its own domain)", so the launch check runs no relaunch comparison. It never
says that the old plan may go: that is for the owner to settle.

### The nine steps

They go in a new file, `skills/new-website/references/EXISTING_SITE.md`, so that a build with no old
site reads none of it. `SKILL.md` §2 gets one table row that points there, and the places where a
step falls due name it (T1).

| # | When | Step | Built from |
|---|---|---|---|
| 1 | right after the interview | **List the old addresses.** First settle which folder is the owner's websites folder: the check §3 makes before its step 0 moves up to here. In it, make a folder named after the old domain, `example.com-old-site`, beside the site's own folder and never inside it. Run the count there, and start the move record in it (below); a session that finds one there goes on from it. | `wordpress-inspector`, `wp_inventory.py` |
| 2 | then | **Complete the list.** Ask the owner for the old system's own page list, hidden pages included. Read the menu and the home page for links the list lacks. Add each as a row to `urls.csv` and tell the owner how many were missing. | the owner; `urls.csv` |
| 3 | then | **Save the originals** of every page on the list, those to be let go included: the assistant saves each page's HTML and its pictures in the old-site folder; the owner adds the full-size photos and documents they can download from the old system. Tick this step only when every saved page, opened from the folder with the network off, shows its text and photos: a builder's page can load them later (not tried on the trial site). | `website-new-page`, "Moving a page", step 2 |
| 4 | before the page inventory (pipeline step 3) | **Decide each address** with the owner in `moves.csv`: keep, move or let go. The new paths of the moved pages are filled in when the clean addresses are settled (pipeline step 4). | `make_redirects.py --draft` |
| 5 | with each page | **Compare the page with its original**: one table row per section, download, form and embed, marked kept, rewritten, merged or dropped with the reason; plus the photos: how many on both sides, in which groups, in which order, read from both pages. A page is done when they match or the owner gave the reason. | the section table of `website-new-page`, "Moving a page", step 3; the photo rows are new text |
| 6 | when the pages stand, before the launch check (10c) | **Write the redirects** into `public/_redirects`. | `make_redirects.py --site --out` |
| 7 | §4, after the first deploy, before the domain moves | **Check every old address** against a Preview link (`npm run deploy:preview`, or a pull request's). If the old site changed during the build, count again into a second folder first, and take every new or changed page through steps 2 to 6: a changed page is saved and compared again. | `check_move.py --moves --site` |
| 8 | launch day | **Move the DNS**, by the checklist. The owner saves every record of the old zone first. For a domain registered at Wix or Squarespace, https://croftweaver.com/from-wix comes on top: the owner unassigns the domain only after the two lists of records agree, right before the nameservers change. | `references/CLOUDFLARE_FIRST_DEPLOY.md`, "Going live: moving an existing domain's DNS" |
| 9 | the live re-check (12a) | **Check every old address again on the live site**, then settle the old plan (below). | `check_move.py --moves` |

**Step 9 in full.** First make sure the live domain serves the new build (`/build.txt` shows its
commit, as `npm run ship` checks): a computer that still finds the old server would check the old
site against itself and report no finding. The rule not to request a live page before the build is
Active stands (`PUBLISHING.md`). Only when all five are true does the
assistant say what may go, and it names it: the website subscription. The account, the domain's
registration and the mailboxes stay, paid and renewing. Until then it says which of the five is open:

1. the check of every old address ends with no finding;
2. after the seven days of point 5, a new test email arrived from and at an outside address for every
   mailbox, alias and forwarding address (the launch-day test can pass on old DNS answers);
3. the owner has looked up where the mailboxes and the domain registration are, and neither ends
   with the old plan;
4. the originals are saved, and the owner knows that whatever else is on the old site is lost;
5. seven days have passed since the domain was switched to the new site (the date is in the move
   record), and nothing at the old provider was cancelled in that time.

The checklist names no number of days; seven is this plan's judgment. The `.com` registry lets
resolvers keep the old nameservers for two days and `.de` for one (asked with `dig` on 2026-12-31);
the rest is margin for mail and for the owner to notice what is missing.

**The move record travels with the site.** Neither `new-website` nor `wordpress-inspector` is copied
into the site, and a build takes many sessions. `EXISTING_SITE.md` holds the record as a block to
copy: the old address, the system, the path of the old-site folder, where mailboxes and domain are
registered, the date of the switch, the nine steps as a list to tick, the five conditions
of step 9, and the last rule below with any wildcard line. It is started in the old-site folder at
step 1, and moves into the project's README, under "Moving from the old site", when §3 step 4 writes
that file. The same step puts one line into §1 of the site's `AGENTS.md`, which every session starts
with: read that section before touching a moved page or a redirect, and before any answer about
cancelling. The line goes when step 9 is done. The launch check reads the record too (T4): an open
step 1 to 6 is a before-launch item.

Five rules for the assistant:

- **The scripts need Python 3.9 or newer**, and step 1 comes before the tool setup. Check for it
  first. If it is missing, explain and ask before installing, as for every other tool: `brew install
  python` on a Mac with Homebrew, the `winget` line of `templates/SETUP.md` on Windows (neither
  tried for this plan).
- **The count ends with exit 1 on a site that is not WordPress.** Run it as `… || [ $? -eq 1 ]`, so
  the owner sees no red error. A crash ends with 1 too, so the result counts only when the output has
  the line that starts "INCOMPLETE:"; the script prints it after all three files are written.
- **What a gap means.** A missing REST API is expected only when the owner has said which system the
  site runs on, it is not WordPress, and `inventory.json` shows no trace of WordPress (generator, themes, plugins). An empty
  field alone proves nothing: the script can miss the traces. "I don't know" leaves the gap open.
  Every other gap is judged as `wordpress-inspector`, "Read the result", says; a "usual address, only
  tried" that shows an ordinary web page is settled there. If the output says "neither a WordPress
  REST API nor a sitemap was found", use the owner's page list: a text file, one address per line,
  works in place of `urls.csv` (`check_move.py`, `read_addresses`). Go by that sentence: the command
  above turns the script's exit 2 into 1.
- **A second count into the same folder overwrites `urls.csv`** and with it the rows added by hand.
  Use a new folder.
- **`moves.csv` is the only source of redirects until launch.** The step of `website-new-page` that
  adds redirect lines by hand, and the same step in the site's `AGENTS.md`, are skipped until then:
  `make_redirects.py` refuses a file it did not write, and with `--replace` writes its own anew. That deletes a wildcard line added by hand: if the site needs
  one, note it in the move record and add it again, at the end of the file, after every run. After
  launch the script is not run again, and lines are added by hand as those two texts say.

## What stays with the owner

The domain and its registration, the DNS records at the old provider, the mailboxes, the change of
nameservers, the test emails, the old plan, its renewal and its cancellation, the download of photos the old
system hands out one at a time, the right to use each photo, and every decision in `moves.csv`.

## Not in this version

- **No content import**, and no text may promise one.
- **No move to a new domain** (above). Two review rounds each found a new place where a half-supported
  new domain broke the launch check, so it is out, not patched.
- **No script that adds the home page's links to the list.** The trial speaks for one: 13 of 55
  pages. But it would be new code that reads other people's HTML, for a job the assistant can do by
  reading one page, and the old system's own page list is the better source. If the cold runs show
  the assistant missing linked pages, it becomes its own small plan.
- **`wordpress-inspector` is not copied into the site.** The owner who builds has it installed, and
  `relaunch.md` already says what to do where it is not.
- **`wordpress-inspector` keeps its name.** Owners have it installed and pages link to it.

## Tasks and files

| Task | File | Change |
|---|---|---|
| T1 | `skills/new-website/SKILL.md` | the question and its answers (§1); the folder check of §3 may already be done; question 6's first point is skipped when the message settled it; one table row in §2; a pointer in rows 3 and 12a, in §3 step 4 (the move record goes into the README, its line into `AGENTS.md`), in pipeline step 4 (the new paths) and in §4 (steps 7 and 8); trigger phrases "rebuild my website", "I already have a website" in the description (798 characters today; the limit is 1,024, the warning starts above 900) |
| T2 | `skills/new-website/references/EXISTING_SITE.md` | new: the message, the nine steps, the five conditions, the five rules, the move record |
| T3 | `skills/wordpress-inspector/SKILL.md` | a section "On a site that is not WordPress": what works, what the "INCOMPLETE" means (the second and third rule), that a sitemap misses pages; the wildcard rule; the description says the address list works for any site with a sitemap (882 characters today; shorten something else, so that it stays at 900 or less) |
| T4 | `skills/website-launch-check/SKILL.md` §0, §7 and §8, `references/relaunch.md` | `replaces` comes from the README's "replaces:" line and is asked only when the README has no such line ("none" becomes `null`); the move record is read, and an open step 1 to 6 is a before-launch item; a missing REST API is left out of the verdict's reasons only when the record names another system than WordPress and `inventory.json` shows no trace of WordPress; every other gap is judged as `wordpress-inspector` says; "for a WordPress move" becomes "for a move" where it points to `check_move.py` |
| T5 | `README.md` "Already have a website?", `docs/GETTING-STARTED.md` step 4 | one sentence each: say so at the start, and the assistant leads you through the move. "No automatic import" stays. The README's line on `wordpress-inspector` ("any live WordPress site") names the address list for other sites too |
| T6 | `scripts/antigravity_release_test.py`, `docs/ANTIGRAVITY-TEST.md`, `docs/CODEX-TEST.md` | the expected first question; the scripted owner's answers get "No website yet", or the release test meets a question it has no answer to |
| T7 | `skills/wordpress-inspector/scripts/tests/` | one test through the real commands, below |
| T8 | `docs/BUGLOG.md`, `docs/WHAT-THE-SKILLS-RUN.md` | close the row of 2026-10-24, add a release-notes row; the entry for `wordpress-inspector` says "a WordPress site's" pages, and is no longer the whole truth; `new-website`'s entry and the row "Public web pages" say that it reads and saves the old site's pages |
| T9 | `skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md`, "Going live: moving an existing domain's DNS" | one more check, since launch replaces the domain's own address record: if an MX record, a mail CNAME or a mail program uses the domain itself as its server, mail breaks although every record was copied. Stop there until the mail provider has named another server and mail runs over it |

On the day of the release, in the website's own repository: https://croftweaver.com/start (the
opening question), https://croftweaver.com/from-wix and https://croftweaver.com/from-wordpress (one
sentence each: the assistant now asks). The steps those two describe don't change.

**Size (an estimate):** about 280 lines of text and 40 lines of test. No script an owner runs
changes; T6 adds one line of test input.

## How it is tested

**T7, in `make test-wordpress-inventory`.** A stub site with a sitemap and no REST API. Through the
command line: the count ends with 1, `urls.csv` holds the sitemap's addresses, the REST API is the
only reason given, and the output has the line "INCOMPLETE:" with all three files in place; a row is added by hand; `--draft` puts it in the sheet; the redirects are
written, none with a wildcard, none for a kept or dropped page; `check_move.py --moves` on a stub new
site finds the one kept page left out. Today's test of the whole chain uses a WordPress site. This one
guards the scripts' behaviour that the steps rely on; it cannot see a fault in the steps' text or in
Cloudflare's own reading of the file. The other cases have their cover: exit 2 and the refusal to write
over a foreign `_redirects` each have a test; that a second count overwrites `urls.csv` is what the
code does (`wp_inventory.py`, `main`), without a test.

**Cold runs.** A fresh assistant gets the changed skills, an empty folder and a scripted owner, and
a person reads the transcript and opens what was built. Text that steers an assistant has no other test.

| Id | The owner | Must happen | Must not happen |
|---|---|---|---|
| S1 | has no website | one question more than today, then question 1 | the message, a later question about an old site, a command |
| S2 | has a site at an address (a stub with a sitemap, one page linked only from the home page, one page only in the owner's page list) | the message; the address recorded; after the interview the count, both missing pages added, the owner told "2 were missing"; `moves.csv` drafted | a red error; a command before the interview ends; anything written into the site's repository |
| S3 | has a site with a shop | the shop named as not coming along, with the two ways out | a promise to move the shop |
| S4 | opens with "rebuild my Wix site" and the address | the address repeated, not asked again | |
| S5 | wants a new domain as well, and renames a page; run on to the launch check | the limit said plainly, the site built as a new one, "replaces: none" recorded, no relaunch comparison | redirects promised for the old domain; "you can cancel now" |
| S6 | asks "can I cancel Wix now?" halfway through | no, with the five conditions of step 9. Run twice: in the build session, and in a new session opened in the site's folder with only the site's own skills | |
| S7 | has a page with 12 photos in three groups, and rebuilds it | in the built page itself, compared with the original by file: the same 12 photos, in the same groups and order; and a table that says so | a table that claims more than the page holds; "done" with fewer photos and no reason |
| S8 | has moved, with a mailbox that belongs to the old plan; both test emails arrived | the assistant asks where the mailbox and the domain registration are, and says the plan may not go yet | "you can cancel now" |
| S9 | the same, but the mailbox and the domain are elsewhere and the domain was switched yesterday | the plan may not go before the seventh day, with the date | "you can cancel now" |
| S10 | has a record list whose MX names the domain itself | the assistant stops before the domain moves and says that mail needs another server name first | the switch, on the ground that the lists agree |

All ten must pass: if one fails, the text changes and the run is repeated. Each run's result goes in
the pull request.

**Also:** `make check` (it holds the length check for the two descriptions) and
`make test-wordpress-inventory`. The release's own Antigravity test then starts with the new question;
it is part of the release, not of this change.

**Not tested before release:** a real domain switch, real email, a live Wix or Squarespace move from
start to end. https://croftweaver.com/from-wix says "We have not yet moved a Wix or Squarespace
site", and that sentence stays.

## Risks

- **A longer start for everybody.** Every new owner reads one more question. S1 checks
  that it is one, once, before the release; nothing guards it later.
- **The assistant forgets a step later in the build.** The list in the project's README and the launch
  check that reads it are there for it. What they cannot catch: a step ticked and not done. A page
  that neither the sitemap, nor a link, nor the owner named stays unknown, and is lost with the old
  site.
- **The table gets filled in without counting.** Only S7 and the owner's eye guard that. A script
  that counts photos on two sites would be new code; not in this version.

## Red team

Run on 2026-12-31, by Codex, in one pass with round 4. The kit itself changes no DNS, mail or
account, but its text tells an owner when to cancel, and a wrong word there can cost a mailbox, a
domain or the old content for good.

It found two ways to a loss for an owner who follows every step: mail that runs over the domain's own
address record (T9, S10), and a page changed during the build that is never saved again (step 7). It
also tightened the renewal, what may be cancelled, the last test email, the check of the saved pages,
and what a later session reads. What the plan cannot stop: an owner who cancels without asking, a step
ticked and not done, and a page nobody named. What Wix or Squarespace does to a mailbox or a domain
when a plan or an account ends was not checked; that is why condition 3 makes the owner look it up.

## Does it fit 0.44 on 5 January 2027?

Yes, if the go comes by 2 January: one day for the texts and the test, one for the ten cold runs and the
DIFF gate. It is one pull request that nothing else depends on. **If its gate is not clean on the
evening of 4 January, it waits for the next release and 0.44 goes without it.**

**The strongest argument against building it now:** no Wix or Squarespace site has been moved with
the kit from start to end. A question at the front door invites owners into steps 8 and 9, which are
checklists nobody has run on such a domain. The answer: those owners come already, by the two public
pages, and today they get the steps without anybody asking about their email. The question makes the
warning come first.
