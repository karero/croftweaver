# A new site that replaces an old one

Read this when the owner answered yes to the opening question (`SKILL.md` §1), and again
before each of the nine steps below. A build with no old site needs none of it. Say everything
in the owner's language.

## The message

Say it once, right after the yes and before question 1, in plain words, with these six points:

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

Record the answers to 4, 5 and 6 with the interview answers. Where the owner names a newer
draft or folder, settle which one is the master source before anything is copied.

## A new domain

Moving to a new domain is outside this version, whole: **none of the nine steps below runs.**
Say so plainly. The old domain has to forward each old address itself, which the new site's
redirect file cannot do (`website-new-page`, "Moving a page from an old site"). Build the site
as a new one, use that section for each page the owner wants to bring, and take back two things
from the message: point 2 (no list of old addresses is made) and, in point 3, the last step (none
comes). The rest of point 3 stands: keep the old domain and the mailboxes paid. Before
cancelling anything, check that neither ends with the old plan, and that the old plan is not
what forwards the old addresses. Record
`replaces: none (the old site at <address> keeps its own domain)`, so the launch check runs no
relaunch comparison. Never say that the old plan may go: that is for the owner to settle.

## The nine steps

| # | When |
|---|---|
| 1, 2, 3, 4 | right after the interview, in this order; step 4 at the latest before the page inventory (pipeline step 3) |
| 5 | with each page |
| 6 | when the pages stand, before the launch check (10c) |
| 7 | §4, after the first deploy, before launch day |
| 8 | launch day |
| 9 | the live re-check (12a) |

Where a step needs a script, it is in the `scripts/` folder of the `wordpress-inspector` skill,
which sits next to this skill's folder. Find it with your file tools and put its full path in
place of `<inspector>`. The scripts work on any site with a sitemap, WordPress or not.

### 1. List the old addresses

1. Settle the owner's websites folder now: the check `SKILL.md` §3 makes before its step 0. §3
   does not ask again.
2. In it, make a folder named after the old domain without `www.`, such as
   `example.com-old-site`, **beside** the site's own folder and never inside it. Everything
   about the old site goes there, and none of it into the site's repository.
3. In it, start the move record (below) as `MOVE.md`. If a session finds a record there, or in
   the project's `README.md`, it goes on from it.
4. Check for Python 3.9 or newer: `python3 --version 2>/dev/null || echo "no Python"`. On
   Windows it is `python`; in PowerShell run `python --version` alone, and leave the `|| …` off
   the count's command below, whose exit code 1 is then expected. On a Mac, a window
   offering developer tools means there is no Python yet. If it is missing, explain what for and
   ask before installing, as for every other tool: `brew install python` on a Mac with Homebrew,
   the `winget` line of `templates/SETUP.md` on Windows.
5. Run the count in the old-site folder:

   ```bash
   python3 "<inspector>/wp_inventory.py" https://example.com --out ./inventory || [ $? -eq 1 ]
   ```

   It waits a second between its requests to the old site, so it takes a while. Exit code 1 is
   normal for a site that is not WordPress, and the `|| …` keeps it from showing as an error.
   If there is no `inventory` folder afterwards, see rule 3 below.

### 2. Complete the list

Ask the owner for the old system's own list of pages, hidden ones included (most editors have a
Pages panel or list), and wait for it. Then open the home page and read it and its menu for links
the count lacks. Add each missing page, from either source, to `./inventory/urls.csv` as a row of
its own with its full address in the `url` column, the other columns empty. Then tell the owner,
as a number and with their names, how many pages the count had missed: "2 were missing: …", or
"none was missing". A shop or bookings address on another host is not one of the site's pages.

### 3. Save the originals

Save **every** page on the list, those to be let go included, into `originals/` in the old-site
folder: each page's HTML and its pictures, with the image addresses in the saved copy pointing to
the saved files. A builder's page can load text and photos by script, so a plain download may be
empty: then the owner saves it from their browser (Save Page As → Web page, complete). The owner
adds the full-size photos and documents they can download from the old system.

Tick the step only when every saved page, opened from the folder with the network off, shows its
text and photos (the owner opens them with Wi-Fi off, or your browser tool does with the network
blocked).

### 4. Decide each address

```bash
python3 "<inspector>/make_redirects.py" ./inventory/urls.csv --draft ./inventory/moves.csv
```

Go through `moves.csv` with the owner: a new path, `keep` (same address) or `let go` in each row.
New paths of moved pages are filled in when the clean addresses are settled (pipeline step 4).
An address the sheet lacks gets a row in `urls.csv` and in `moves.csv`.

### 5. Compare each page with its original

For each page, keep a table in its page document, `docs/pages/<slug>.md` (the section table of
`website-new-page`, "Moving a page", step 3): one row for each section, download, form and embed
of the original, marked **kept**, **rewritten**, **merged into** another section, or
**dropped** with the reason.

Add rows for the photos: how many on the original and on the new page, in which groups, in which
order, and which photo is the cover. **Read these from both pages**, the saved original and the
built page. Never guess the order or the cover. Keep each file's original name, or write the old
and new name in the table, so each photo can be traced. A page is done when they match, or the
owner gave the reason for what does not. A table may claim only what the built page holds.

### 6. Write the redirects

When the pages stand, before the launch check, run in the old-site folder:

```bash
python3 "<inspector>/make_redirects.py" ./inventory/urls.csv ./inventory/moves.csv --site https://example.com --out ../<site>/public/_redirects
```

`--site` is the old site's live address. A rerun takes `--replace`. Exit 1 means the file was
written but something is open: read what it lists, and settle it. A wildcard line added by hand,
if the site needs one, goes **last** in the file.

### 7. Check every old address on a Preview link

After the first deploy and before launch day. First ask the owner what changed on the old
site during the build. If anything did, count again into a **second** folder
(`--out ./inventory-2`), compare its list with the first, and add every new page to
`./inventory/urls.csv` and `./inventory/moves.csv`, which stay the working lists. Take every new
page, and every page the owner names as changed, through steps 2 to 6: a changed page is saved
and compared again. Then run, against a Preview link
(`npm run deploy:preview`, or a pull request's):

```bash
python3 "<inspector>/check_move.py" ./inventory/urls.csv https://<preview link> --moves ./inventory/moves.csv --site https://example.com --out ./move-check
```

### 8. Move the domain to the new site

On launch day, by the checklist: `CLOUDFLARE_FIRST_DEPLOY.md`, "Going live: moving an existing
domain's DNS", its mail check included. The owner saves every record of the old zone first.

**Before anything is unassigned or changed**, look in the saved records at two things:

- **Several address records.** Count the A, AAAA and CNAME rows at the name the new site will
  answer on. With more than one, the attach stops. Agree now that all but one are deleted by hand
  right before it, and added back from the saved list if the attach is refused.
- **The other name.** The new site is attached at one name, `example.com` or `www.example.com`.
  Where the saved records have an address record (A, AAAA or CNAME) at the other one too, it must
  forward there, path kept. Set that up on launch day, after the attach: **every** address record
  at that name proxied, however many there are, a redirect rule, and Always Use HTTPS on.
  Cloudflare's two examples:
  https://developers.cloudflare.com/rules/url-forwarding/examples/redirect-www-to-root/ and
  https://developers.cloudflare.com/rules/url-forwarding/examples/redirect-root-to-www/

Where the domain is not on Cloudflare yet, its nameservers change now. The setup script needs
that done, so its stages run after the change. The first deploy does not wait: Workers Builds by
hand or `npm run deploy:live` make the Worker with no domain, and step 7's Preview link then comes
from `npm run deploy:preview` or a pull request's build. For a domain registered at Wix or
Squarespace, https://croftweaver.com/from-wix comes on top, and the nameservers stay as they are
until launch day: the owner unassigns the domain only after the two lists of records agree, right
before the nameservers change. Tell them the domain may show nothing until the new site is
attached. Then attach the domain to the new site ("Launch day" there).

In the move record, write the day the live `/build.txt` first shows the new commit, **not** the
day the nameservers changed: the seven days of step 9 count from it.

### 9. Check the live site, then settle the old plan

First make sure the live domain serves the new build: `/build.txt` shows its commit, as
`npm run ship` checks. A computer that still finds the old server would check the old site
against itself and can report no finding. Never request a new page on the live domain before its
build is Active (`PUBLISHING.md`). Then:

```bash
python3 "<inspector>/check_move.py" ./inventory/urls.csv https://example.com --moves ./inventory/moves.csv --out ./move-check-live
```

`check_move.py` treats `www.` and the bare name as one, and asks only the address you give it.
So where the saved list has an address record for the other name, request it too (`curl -sSL`,
which follows the forward): its `/build.txt` must show the new commit, and one old page deep in
the site must arrive on the new one. With several address records one request reaches only one of
them, so look in the Cloudflare dashboard too: every one of them is proxied.

Only when **all five** are true say what may go, and name it: **the website subscription**. The
account, the domain's registration and the mailboxes stay, paid and renewing. Until then, say
which of the five is open:

1. the check of every old address ends with no finding, and the old site's other name (with or
   without `www.`), where the saved list has an address record for it, forwards to the new site;
2. after the seven days of point 5, a new test email arrived from and at an outside address for
   every mailbox, alias and forwarding address (the launch-day test can pass on old DNS answers);
3. the owner has looked up where the mailboxes and the domain registration are, and neither ends
   with the old plan (if they have not, ask where each is);
4. the originals are saved, and the owner knows that whatever else is on the old site is lost;
5. seven days have passed since the domain was switched to the new site (the date is in the move
   record), and nothing at the old provider was cancelled in that time.

The answer to "can I cancel now?" is **no** until then, at any point of the build. Once the
domain has switched, say which date the seven days end; before that, they have not begun.

## Rules for you

1. **The scripts need Python 3.9 or newer**, and step 1 comes before the tool setup: check it
   first (step 1).
2. **The count ends with exit 1 on a site that is not WordPress.** A crash ends with 1 too, so
   the result counts only when the output has the line that starts `INCOMPLETE:` (or
   `complete:`); the script prints it after all three files are written.
3. **What a gap means.** A missing REST API is expected only when the owner has said which system
   the site runs on, it is not WordPress, and `inventory.json` shows no trace of WordPress
   (generator, themes, plugins). An empty field alone proves nothing: the script can miss the
   traces. "I don't know" leaves the gap open. Judge every other gap as `wordpress-inspector`,
   "Read the result", says; a "usual address, only tried" that shows an ordinary web page is
   settled there. If the output says `neither a WordPress REST API nor a sitemap was found`,
   use the owner's page list instead: nothing was written, so make the `inventory` folder and
   save the list as `inventory/urls.csv`, one address per line (a plain text file works under
   that name). Go by that sentence, since the command above turns the script's exit 2 into 1.
   Any other message with no `inventory` folder: read it to the owner and try again later; if it
   stays, use their page list the same way.
4. **A second count into the same folder overwrites `urls.csv`**, and with it the rows added by
   hand. Use a new folder.
5. **`moves.csv` is the only source of redirects until launch.** The step of `website-new-page`
   that adds redirect lines by hand, and the same step in the site's `AGENTS.md`, are skipped
   until then: `make_redirects.py` refuses a file it did not write, and with `--replace` writes
   its own anew. That deletes a wildcard line added by hand: note it in the move record and add
   it again, at the end of the file, after every run. After launch the script is not run again,
   and lines are added by hand as those two texts say.

## The move record

Start it at step 1 as `MOVE.md` in the old-site folder. When `SKILL.md` §3 step 4 writes the
project's `README.md`, move it there, under "Moving from the old site" (its `replaces:` line is
the README's one such line; delete `MOVE.md`). In the same step, add this line at the end of §1
of the site's `AGENTS.md`, which every session starts with:

> **This site replaces an older one.** Before you touch a moved page or a redirect, and before
> any answer about cancelling the old plan, domain or mail, read "Moving from the old site" in
> `README.md`.

Remove that line when step 9 is done. Tick a step only when it is done. Where the repository is
public, ask the owner before the folder's path, the mail provider or the registrar goes into it,
and leave out what they do not want there.

```markdown
## Moving from the old site

replaces: https://example.com
- Old system: [Wix, Squarespace, WordPress, …]
- Old-site folder (not in this repository): [full path]
- Mailboxes are at: [not yet looked up]
- Domain registration is at: [not yet looked up]
- Domain switched to the new site on: [not yet]
- Wildcard lines in public/_redirects (go last; add again after every run): none

Steps (how each is done: the `new-website` skill, `references/EXISTING_SITE.md`; where that skill
is not installed, ask the owner to install Croftweaver before an open step, and do not guess it)
- [ ] 1 Old addresses listed
- [ ] 2 List completed (owner's page list, home page, menu)
- [ ] 3 Originals saved and opened with the network off
- [ ] 4 Each address decided in moves.csv
- [ ] 5 Each page compared with its original (tables in docs/pages/)
- [ ] 6 Redirects written into public/_redirects
- [ ] 7 Every old address checked on a Preview link
- [ ] 8 Domain moved to the new site by the checklist, mail check included
- [ ] 9 Every old address checked on the live site, then the old plan settled

Until launch, moves.csv (in the old-site folder) is the only source of redirects: add no line to
public/_redirects by hand, also not for a page renamed here. The wildcard lines listed above are
the one exception.

Cancel nothing until all five are true. Even then only the website subscription may go: the
account, the domain's registration and the mailboxes stay, paid and renewing. Until then the
answer is "not yet", with what is still open:
- [ ] 1 The check of every old address ends with no finding (live: first /build.txt shows the new commit),
  and the old site's other name (with or without www.), where the saved list has an address record
  for it, forwards to the new site
- [ ] 2 Seven days after the switch, a new test email arrived from and at an outside address for
  every mailbox, alias and forwarding address
- [ ] 3 Looked up where the mailboxes and the domain registration are; neither ends with the old plan
- [ ] 4 Originals saved, and the owner knows whatever else is on the old site is lost
- [ ] 5 Seven days have passed since the switch (date above), nothing cancelled at the old provider
```
