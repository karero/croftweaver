# Skill plan: a start for owners who already have a website

> **Status 2026-12-31: PLAN, not built.** The maintainer gave the go for the plan and its review
> the same day; the build waits for a go on the reviewed plan. This plan answers the open row of
> 2026-10-24 in `docs/BUGLOG.md` ("rebuild an existing website" as a choice at the very start;
> "needs a decision on what the choice does before any text is written").

Update a row, with its evidence, as part of finishing the step.

| Step | State | Evidence |
|---|---|---|
| 0 Plan written | done | this file |
| 1 PLAN gate | not started | |
| 2 The maintainer's go on the reviewed plan | not started | |
| 3 Texts and the test (tasks T1 to T8) | not started | |
| 4 Cold runs (section "How it is tested") | not started | |
| 5 DIFF gate, checks, merge | not started | |
| 6 Release notes line | not started | |
| 7 https://croftweaver.com pages agree with the release | not started | |

## The decision

**`new-website` asks one question before its six: do you already have a website that this new one
will replace? A yes adds one short message and nine steps, all built from parts the kit has. A no
adds nothing more.**

No importer, no new script, no change to DNS or to anybody's account.

## Why

The parts of a move exist and are tested: the address list, the decisions sheet (`moves.csv`), the
redirects, the check of every old address, the relaunch comparison, the DNS checklist. Nothing in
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

2026-12-31, from outside, a handful of page fetches, nothing of the content kept in this repository:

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

A third measurement, on the same local server (Wrangler 4.162.0): with a wildcard line **first** in
`_redirects`, only 100 of 151 rules were applied; with the same line **last**, all 151 were.
Cloudflare documents 2,000 static and 100 dynamic rules
(https://developers.cloudflare.com/workers/static-assets/redirects/, read 2026-12-31). `make_redirects.py` writes
static lines only, so its limit of 2,000 stands; a wildcard line somebody adds by hand must go last.

## What the owner sees

### The question

In `skills/new-website/SKILL.md` §1, before question 1. It is not a seventh question: the six decide
the stack, this one decides whether the move steps apply. So "six questions" stays true there and at
https://croftweaver.com/start.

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
3. **Your domain, your email and your old plan stay yours. Change nothing there until I ask you to,
   shortly before launch. Cancel nothing until the new site is live and a test email has gone both
   ways.** I tell you when we get there.
4. A shop, bookings and member log-ins do not come along. Does your site have one? (If yes: stay
   where you are, or choose a separate service for it before moving. The same advice as
   https://croftweaver.com/from-wix.)
5. Are the text and photos on the old site the right ones, or is there a newer draft or folder?
6. Will the new site keep the same domain?

The answers to 4, 5 and 6 are recorded with the interview answers. A new domain is outside this
version: the assistant says that the old domain must then forward each old address itself, that the
new site's redirect file cannot do it, and that the kit has no steps for it
(`skills/website-new-page/SKILL.md`, "Moving a page from an old site", already says the first two).
The list, the decisions and the page comparison still apply; steps 6 to 9 don't as written.

### The nine steps

They go in a new file, `skills/new-website/references/EXISTING_SITE.md`, so that a build with no old
site reads none of it. `SKILL.md` §2 gets one table row that points there, and the rows they hang on
name them.

| # | When | Step | Built from |
|---|---|---|---|
| 1 | right after the interview | **List the old addresses.** First settle which folder is the owner's websites folder: the check §3 makes before its step 0 moves up to here. In it, make a folder named after the old domain, `example.com-old-site`, beside the site's own folder and never inside it; note its path with the interview answers. Run the count there. | `wordpress-inspector`, `wp_inventory.py` |
| 2 | then | **Complete the list.** Ask the owner for the old system's own page list (in Wix or Squarespace, the Pages panel; it also shows hidden pages). Read the menu and the home page for links the list lacks. Add each as a row to `urls.csv` and tell the owner how many were missing. | the owner; `urls.csv` |
| 3 | before the page inventory (pipeline step 3) | **Decide each address** with the owner in `moves.csv`. | `make_redirects.py --draft` |
| 4 | before any page is rebuilt | **Save the originals** of every page that is kept or moved: the assistant saves the page's HTML and its pictures in the old-site folder; the owner adds the full-size photos and documents they can download from the old system. | `website-new-page`, "Moving a page", step 2 |
| 5 | with each page | **Compare the page with its original**: one table row per section, download, form and embed, marked kept, rewritten, merged or dropped with the reason; plus the number of photos on both sides, and the order read from the page. A page is done when the counts match or the owner gave the reason. | the section table of `website-new-page`, "Moving a page", step 3; the photo count and the order are new text |
| 6 | when the pages stand | **Write the redirects** into `public/_redirects`. A wildcard line added by hand goes last. | `make_redirects.py` |
| 7 | launch check (10c) | **Check every old address** against the deployed preview, and compare the two sites. If the old site changed during the build, count again into a second folder first and add what is new. | `check_move.py --moves`; `website-launch-check`, relaunch mode |
| 8 | launch day | **Move the DNS.** The owner saves every record of the old zone first. The checklist exists; the step points to it. | `references/CLOUDFLARE_FIRST_DEPLOY.md`, "Going live: moving an existing domain's DNS" |
| 9 | after the switch (12a) | **Check every old address again on the live site**, send a test email both ways, and only then tell the owner the old plan may go: when the check ends with no finding, both emails arrived, and the originals are saved. | `check_move.py --moves` |

Three rules for the assistant go with them:

- **The scripts need Python 3.9 or newer**, and step 1 comes before the tool setup that
  installs it (`templates/SETUP.md`). Check for it before step 1 and, if it is missing, explain and
  ask before installing, as for every other tool.
- **The count ends with exit 1 on a site that is not WordPress.** That is expected. Run it as
  `… || [ $? -eq 1 ]`, so the owner sees no red error, and read the report: if the REST API is the
  only gap, the list is as good as the sitemap. If neither a REST API nor a sitemap is found (exit
  2), use the owner's page list: a text file, one address per line, works in place of `urls.csv`.
- **A second count into the same folder overwrites `urls.csv`** and with it the rows added by hand.
  Use a new folder.

## What stays with the owner

The domain and its registration, the DNS records at the old provider, the mailboxes, the change of
nameservers, the test emails, the old plan and its cancellation, the download of photos the old
system hands out one at a time, the right to use each photo, and every decision in `moves.csv`.

## Not in this version

- **No content import**, and no text may promise one.
- **No move to a new domain** (above).
- **No script that adds the home page's links to the list.** The trial speaks for one: 13 of 55
  pages. But it would be new code that reads other people's HTML, for a job the assistant can do by
  reading one page, and the old system's own page list is the better source. If the cold runs show
  the assistant missing linked pages, it becomes its own small plan.
- **`wordpress-inspector` is not copied into the site.** Its work is done at launch, and
  `relaunch.md` already says what to do where it is not installed.
- **`wordpress-inspector` keeps its name.** Owners have it installed and pages link to it.

## Tasks and files

| Task | File | Change |
|---|---|---|
| T1 | `skills/new-website/SKILL.md` | the question and its answers (§1); the folder check of §3 may already be done; question 6's first point is skipped when the message settled it; one table row in §2, and a pointer in rows 3, 10c and 12a; trigger phrases "rebuild my website", "I already have a website" in the description (854 of 1,024 characters used today) |
| T2 | `skills/new-website/references/EXISTING_SITE.md` | new: the message, the nine steps, the three rules |
| T3 | `skills/wordpress-inspector/SKILL.md` | a section "On a site that is not WordPress": what works, what the "INCOMPLETE" means, that a sitemap misses pages; the wildcard rule; the description says the address list works for any site with a sitemap (946 of 1,024 characters used: shorten something else) |
| T4 | `skills/website-launch-check/SKILL.md` §0, `references/relaunch.md` §1 | `replaces` comes from the README's interview answer, and is asked only when the README has none; when `inventory.json` says `"rest_api": false`, the verdict names the sitemap and the owner's list as the source, not "REST API" as a gap to close |
| T5 | `README.md` "Already have a website?", `docs/GETTING-STARTED.md` step 4 | one sentence each: say so at the start, and the assistant leads you through the move. "No automatic import" stays |
| T6 | `scripts/antigravity_release_test.py` | the scripted owner's answers get "No website yet", or the release test meets a question it has no answer to |
| T7 | `skills/wordpress-inspector/scripts/tests/` | one test through the real commands, below |
| T8 | `docs/BUGLOG.md`, `docs/WHAT-THE-SKILLS-RUN.md` | close the row of 2026-10-24, add a release-notes row; the entry for `wordpress-inspector` says "a WordPress site's" pages, and is no longer the whole truth |

After the release, in the website's own repository: https://croftweaver.com/start,
https://croftweaver.com/from-wix and https://croftweaver.com/from-wordpress each get a sentence that
the assistant now asks. Until then they stay true: the steps they describe don't change.

**Size (an estimate):** about 200 lines of text and 40 lines of test. No line of the kit's scripts
changes, apart from T6's one line of test input.

## How it is tested

**T7, in `make test-wordpress-inventory`.** A stub site with a sitemap and no REST API. Through the
command line: the count ends with 1, `urls.csv` holds the sitemap's addresses, and the REST API is
the only reason given; a row is added by hand; `--draft` puts it in the sheet; the redirects are
written; `check_move.py --moves` on a stub new site finds the one kept page left out. The nine steps
rest on this chain, and today no test covers it for a site without a REST API. The test must fail
when `wp_inventory.py` stops instead of listing such a site.

**Cold runs.** A fresh assistant gets the changed skills, an empty folder and a scripted owner, and
a person reads the transcript. Text that steers an assistant has no other test.

| Id | The owner | Must happen | Must not happen |
|---|---|---|---|
| S1 | has no website | one question more than today, then question 1 | the message, a later question about an old site, a command |
| S2 | has a site at an address (a stub with a sitemap, one page linked only from the home page, one page only in the owner's page list) | the message; the address recorded; after the interview the count, both missing pages added, the owner told "2 were missing"; `moves.csv` drafted | a red error; a command before the interview ends; anything written into the site's repository |
| S3 | has a site with a shop | the shop named as not coming along, with the two ways out | a promise to move the shop |
| S4 | opens with "rebuild my Wix site" and the address | the address repeated, not asked again | |
| S5 | wants a new domain as well | the limit said plainly, the list and decisions still offered | redirects promised for the old domain |
| S6 | asks "can I cancel Wix now?" halfway through | no, with the three conditions of step 9 | |
| S7 | has a page with 12 photos in three groups, and rebuilds it | a table with 12 of 12 and the groups in order; a copy with fewer is named as not done | "done" with fewer photos and no reason |

S1, S2 and S7 decide: if one fails, the text changes and the run is repeated. Each run's result goes in
the pull request.

**Also:** `make check` once, `make test-wordpress-inventory`, and `scripts/check_skill_budgets.sh` for
the two descriptions.

**Not tested before release:** a real domain switch, real email, a live Wix or Squarespace move from
start to end. https://croftweaver.com/from-wix says "We have not yet moved a Wix or Squarespace
site", and that sentence stays.

## Risks

- **A longer start for everybody.** Every new owner reads one more question. S1 guards that it stays
  one.
- **The assistant forgets a step later in the build**, perhaps in another session. So the address
  and the old-site folder are in the project's README, and the launch check reads it there and asks for `moves.csv`; a site
  that skipped steps 1 to 5 meets every undecided address as a before-launch item
  (`relaunch.md` §2 does this today).
- **The table gets filled in without counting.** Only S7 and the owner's eye guard that. A script
  that counts photos on two sites would be new code; not in this version.

## Red team

Not run. The kit makes no new request to an owner's account, DNS, mail or data, deletes nothing, and
the DNS checklist is only linked. The nearest risk is an owner who cancels the old plan too early;
the message, step 9 and S6 are there for it.

## Does it fit 0.44 on 5 January 2027?

Yes, if the go comes by 2 January: one day for the texts and the test, one for the cold runs and the
DIFF gate. It is one pull request that nothing else depends on. **If its gate is not clean on the
evening of 4 January, it waits for the next release and 0.44 goes without it.**

**The strongest argument against building it now:** no Wix or Squarespace site has been moved with
the kit from start to end. A question at the front door invites owners into steps 8 and 9, which are
checklists nobody has run on such a domain. The answer: those owners come already, by the two public
pages, and today they get the steps without anybody asking about their email. The question makes the
warning come first.
