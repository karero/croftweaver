# Cloudflare checklist: the settings your site relies on

Your Croftweaver site runs on Cloudflare as a Worker (a site made before kit 0.35 may still be
on Cloudflare's older product, Pages; the steps for it are marked). Most of it works out of the box. A handful
of settings decide whether your privacy page stays true, whether search engines and AI
assistants can reach your pages, and whether visitors connect safely. Go through this list
once after the first deploy, and again whenever Cloudflare redesigns its dashboard. One
item waits: HSTS waits a few days. On a Pages site a second waits: the `.pages.dev` forward,
until your own domain serves the site.

**Fastest way.** Your assistant can make most of these changes for you with one
short-lived token. Section 6 shows how.

**How to read the paths.** `→` means "click". The dashboard is dash.cloudflare.com. Some
settings belong to your **domain** (click your domain's name in the list first), some to
your **Worker** (Workers & Pages → your Worker; on a Pages site, your project), and some
to your **account**. Where
a path says "Security → Settings → filter by …", you land on one long page of settings with
a filter box: pick the filter, then find the setting by name.

The paths come from Cloudflare's own documentation, read on 2026-10-12 (the AI switches in
section 4 and the script monitor in section 3 on 2026-10-14), and from
[`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md)
for the project steps in section 1 (creating the Worker, attaching the domain, and, on a
Pages site, Fail open and the `CANONICAL_URL` variable under Production). None was re-checked in a dashboard for this
list, except the script monitor's switch, its Global tag and its panel, seen on
14 October 2026. Cloudflare moves things around. If a name differs, search the dashboard for the
setting's name.

---

## 1. Set up the site

**While you create the Worker** (Workers & Pages → Create application):

(The four steps for a new Worker below have no box: they are steps to take, not checks of their
own. The boxes that follow are the checks.)

- **Create a Worker from your repository.**
  Workers & Pages → Create application → **Import a repository** → pick the repository. The
  Worker's name comes from `name` in `wrangler.jsonc`. The address a build prints tells you what you have: a
  Worker's ends in `.workers.dev`, a Pages site's in `.pages.dev`. If the
  screen looks different, look for "Import a repository". (The setup script tells you when to
  make this connection, and the other ways to deploy are in
  [`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md).)
- **Build settings:** build command `npm run build`; what the Worker serves comes from
  `wrangler.jsonc`. The form has no production-branch field: the first build runs from `main`.
  A two-stage site: after the import, set the **production branch** to `production` in the
  Worker's **Settings → Builds**, and leave **Preview builds** on. The live build comes with
  the next push to `production`: `npm run ship` after a new commit on `main` (with none, it
  pushes nothing). Make it before launch, which attaches the
  domain. Under Advanced settings pick **Create new token** for the build, so this Worker has a
  token of its own (the build token section of that guide says which rows to cut it down to).

**After the first deploy:**

- **Attach your domain to the Worker.**
  Your assistant's setup script does it on launch day; by hand: Workers & Pages → your Worker →
  Settings → Domains & Routes → Add → Custom domain (labels from the guide, not re-checked).
  Cloudflare refuses the attach while an address record stands at that name, so the old record
  is deleted first, and put back if the attach is refused: `CLOUDFLARE_FIRST_DEPLOY.md`
  ("S" and "A") has the steps. A DNS record on its own is not enough: without the attach
  visitors get an error 522.
- **Nothing to set for a daily limit.** A Worker with no script of its own runs no code
  for a page or a file, so there is no Fail open setting to change (the guide's "no daily
  limit" section has the source).

**If your site is still on Pages** (it answers on `<project>.pages.dev`):

- [ ] **Create a Pages project, not a Worker.**
  Workers & Pages → Create application → **Pages** → Connect to Git. As of October 2026 the
  create screen shows **Workers** in the big box and **Pages** only as a small line of text
  beneath it. That small line is the one you need. If the screen looks different, look for
  the word Pages.
- [ ] **Build settings:** framework preset **Astro**, build command `npm run build`, output
  directory `dist`. A project the kit's setup script makes has no preset, which is fine: the
  build command does the work, and a project made that way built without one. A two-stage site: set **Production branch** to `production` on this
  same form, or it publishes the preview first. To change it later: your project →
  Settings → Builds & deployments → Configure Production deployments, then **Save**. That
  path is for projects connected to Git. A Direct Upload project has no such option: ask
  your assistant.
- [ ] **Attach your domain to the project.**
  Workers & Pages → your project → Custom domains → Set up a domain.
  A DNS record on its own is not enough: without this step visitors get an error 522.
- [ ] **Set Fail open.**
  Workers & Pages → your project → Settings → Runtime → Fail open / closed → **Fail open**.
  Then the site stays online if the free plan's daily Functions allowance runs out.
  Cloudflare has hidden this setting at times. If you don't see it, tell your assistant
  and don't assume the site stays up: the section on Fail open in
  [`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md)
  has the history.

**Once your own domain serves this Pages site** (Active, and `https://yourdomain.com/build.txt`
shows the current build):

- [ ] **Send the `<project>.pages.dev` address to your live domain (301).**
  Ask your assistant to do this. It sets a plain-text variable `CANONICAL_URL` to your live
  address, `https://` and your own domain with nothing after it, under your project →
  Settings → Variables and Secrets → **Production**. Then it publishes the production site
  again: a variable reaches only deployments made after it was set, and a plain commit
  does not publish production on a two-stage site or a Direct Upload project. "After
  go-live" in
  [`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md)
  has the steps for each kind of project. Browsers remember a 301, so a wrong address
  keeps sending visitors to the wrong place after you correct it: the assistant opens
  `build.txt` on that address first, as that section says.
  *Why:* without it the same site answers on two addresses, and the kit's notes say AI
  search engines have been seen citing the `.pages.dev` one. A site scaffolded before this
  redirect existed needs the newer `functions/_middleware.ts` first (same section of that
  file). Preview deployments keep answering 200 with `noindex`. That is meant.
  *Check:* the last command in section 5.

**If your site is a Worker** (the addresses it prints end in `.workers.dev`, not `.pages.dev`; the two
items below are the ones your assistant checks with `--site`):

- [ ] **Keep the live `workers.dev` address off.**
  In the Worker's `wrangler.jsonc`, `"workers_dev": false`. Then the address
  `<worker>.<your-subdomain>.workers.dev` answers 404 and does not show the site, and the site has one home: your own
  domain. Your assistant needs a live version link to check it, because Cloudflare gives the same
  empty answer for a Worker that is off and for one that does not exist. `node move-to-workers.mjs check`
  prints the link.
  *Why:* a second address that serves the same site is how search engines and AI assistants end up
  citing the wrong one.
- [ ] **Preview links carry noindex and no active NEL policy.**
  Version and Preview links of the Worker answer with `x-robots-tag: noindex`, which Cloudflare adds,
  and with no NEL policy (section 3 says why). Your assistant opens each link you give it and tells
  you the one that does not.

Moving an existing domain, with its mail, to Cloudflare is a bigger job: see "Going live"
in [`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md).

## 2. Safe connections (your domain)

- [ ] **Always Use HTTPS: On.**
  Your domain → SSL/TLS → Overview (check the encryption mode is not Off) → Edge
  Certificates → Always Use HTTPS.
- [ ] **Minimum TLS Version: TLS 1.2.**
  Your domain → SSL/TLS → Edge Certificates → Minimum TLS Version. Leave TLS 1.3 on.
  TLS 1.2 is the kit's choice; Cloudflare's page names no recommendation. Devices that
  speak only TLS 1.0 or 1.1 get no connection. Cloudflare's page also says this can't be
  configured for Cloudflare Pages hostnames (a Pages site's `pages.dev` address), so if the TLS check in section 5 still shows
  TLS 1.0 or 1.1 as "Yes", tell your assistant.
- [ ] **HSTS: On, and last.** Do this one when the site has been live and working for a
  few days: browsers remember it, so it removes the easy way back to plain HTTP.
  Your domain → SSL/TLS → Edge Certificates → HTTP Strict Transport Security (HSTS) →
  Enable HSTS. Confirm the warning (**I understand**, **Next**), set these, and **Save**:
  - **Max Age Header:** 6 months. If the domain moved recently, start with 1 month; the
    setting allows 1 to 12.
  - **Apply HSTS policy to subdomains:** On only if every subdomain you use works over
    HTTPS. A mail or other tool on a subdomain may not. If unsure, Off.
  - **Preload:** Off. It needs a max age of 12 months, and Cloudflare's page warns it can
    make a site without HTTPS completely inaccessible.
  - **No-Sniff Header:** Off. The starter already sends `X-Content-Type-Options: nosniff`.

  HSTS also leaves a note in the browser. Its only job is to keep the visitor's own
  connection on HTTPS, and it sends nothing anywhere. If your privacy page says that
  nothing at all is stored on the visitor's device, that is then no longer literally true:
  ask your assistant to add a line about it. That is our judgment, not a ruling. Once HSTS
  is on, don't switch the domain's records to "DNS only", pause Cloudflare, move the
  nameservers away or turn SSL off: if your site then has no working HTTPS, browsers
  refuse it until the max age runs out.

## 3. Keep the privacy page true: no cookies, scripts or tracking you didn't choose

Your privacy page says what the site sets and runs: no cookies, and at most the one
measurement tool you chose when the site was built. These settings stop Cloudflare adding
cookies, scripts or tracking you didn't choose.

- [ ] **Network Error Logging (NEL): Off.** A look, a switch, a check, a rule if the
  header is still there, and a second switch for Cloudflare's script monitor.
  *What it is:* the browser keeps a note, and if it can't reach your site it sends a short
  error report to Cloudflare. Chrome, Edge and other Chromium browsers do this; Firefox
  and Safari don't. When we looked on 12 October 2026, Cloudflare's header set the note to
  seven days (604800 seconds) and asked for failures only.
  *Why off:* your page doesn't need it, the privacy page this kit writes doesn't mention
  it, and it makes the visitor's browser send reports to Cloudflare. In Germany, § 25
  TDDDG asks for consent for storing information on a visitor's device or reading it back,
  unless that is strictly necessary for a service the visitor expressly asked for. We found
  no ruling or guidance on NEL specifically (searched October 2026), so whether it reaches
  NEL is untested. This is a risk, not a verdict, and this is not legal advice. Off avoids
  the question.
  *It can be on without you ever choosing it.* Check, don't assume (section 5).
  1. **Look first.** Run the first command in section 5. If it shows a `nel:` line, note
     the `max_age` number in it: it is how many seconds visitors keep the note.
  2. **The switch.** Cloudflare's guide: Account home → Network → Network Error Logging
     Monitoring. If your dashboard shows **Network** only after you open your domain, use
     it there. Switch it **Off**. Any zone administrator can switch it back on. If the
     switch is missing or greyed out, go straight to step 4.
  3. **Check.** Run the same command again. The `nel:` and `report-to:` lines should be
     gone. A `nel:` line, or a `report-to:` line that names `cf-nel`, is still NEL: step 4,
     whatever else the command shows. A `report-to:` line that sends to an address on
     `csp-reporting.cloudflare.com`, or to an address on your own domain whose path is
     `/cdn-cgi/script-monitor/report`, is Cloudflare's script monitor: step 5.
     [Cloudflare's settings page](https://developers.cloudflare.com/client-side-security/reference/settings/)
     offers that second address only to customers with Client-Side Security Advanced; we
     have not seen it on a live site.
  4. **If they are still there, add a rule that removes them.** When we tried this on a
     Pages site, the switch alone did not stop the header: the setting read "off" through
     Cloudflare's API, and the header was still served half an hour later. Your domain →
     Rules → Overview → Create rule → **Response Header Transform Rule**. Name it "Remove
     NEL headers". Under *When incoming requests match*, choose **All incoming requests**.
     Under *Modify response header*, choose **Remove** and enter the header name `NEL`.
     Select **Set new header**, choose **Remove** again and enter `Report-To`. **Deploy.**
     On the same site this removed both headers within seconds. The rule is set to remove
     `Report-To` from every response, so if your site later sets reporting groups of its
     own, narrow the rule first.
  5. **Switch off Cloudflare's script monitor too, whatever the command showed.**
     Your domain → Security → Settings → filter by **Client-side abuse** →
     **Continuous script monitoring**. Cloudflare's page shows turning it on; this is the
     same switch.
     *What it is:* Cloudflare says it adds a `content-security-policy-report-only` header to
     a sample of pages, and that the visitor's browser then sends reports to Cloudflare
     ([how it works](https://developers.cloudflare.com/client-side-security/how-it-works/)).
     It is not NEL. On the one site where we saw it, the answers that carried it also had a
     `report-to:` line that names `cf-csp-endpoint` and sends to
     `csp-reporting.cloudflare.com`: 2 of 40 answers on 14 October 2026. Step 4's rule had
     been set there on 12 October. We did not read it when we counted, so we can't say
     whether it was working then.
     *Why off:* the visitor's browser sends reports to Cloudflare, and the privacy page this
     kit writes doesn't mention it. If you keep it on, ask your assistant to add to the
     Cloudflare paragraph of your privacy page that visitors' browsers send Cloudflare
     reports about the scripts on your pages. The monitor also has a **Data processing**
     setting (Continuous script monitoring → Configurations → Data processing; on
     14 October 2026 it opened from the tag marked **Global**, in a panel headed
     **Connection target details**). Leave it on **Log host only**, the default. With
     **Log full URI**, Cloudflare says anything sensitive in an address, such as a session
     ID, is logged in clear text for anyone with access to the monitor's dashboard
     ([settings page](https://developers.cloudflare.com/client-side-security/reference/settings/));
     if you choose it, say that on your privacy page too. We found nothing that says what
     the Global tag covers, or what the browser sends under each choice: if you change the
     setting, tell your assistant. We have not checked whether the consent rule in the
     *Why off* at the top of this item (§ 25 TDDDG) reaches the monitor. Log host only and a sentence on your privacy page do not answer
     that: this is a risk, not a verdict, and this is not legal advice. Off avoids the
     question.
     *Check:* it comes on a sample, so one answer without it shows nothing. Switch it off,
     then count with the loop in
     [`CLOUDFLARE_CHECK.md`](../skills/new-website/references/CLOUDFLARE_CHECK.md), with
     your own domain. The count should read `100 clean` (after we switched it off we made
     200 requests and saw no `report-to:` line). An `other` line did not count: tell your
     assistant what the line says. The reference says which address to use. If you can't
     find the switch, or a `header` count shows after you switched it off, tell your
     assistant. Whatever the count, look at the switch on each of your other domains and
     switch it off where it is on: on 14 October 2026 it was on for one of ours and off for
     the others in the same account.
     *The trade-off:* you give up Cloudflare's view of the scripts your visitors load.

  Visitors who came in before can keep the old NEL note until that many seconds have
  passed (the `max_age` from step 1; 604800 seconds is seven days). On a Pages site, the
  `<project>.pages.dev` address is outside your domain, so the rule can't reach it, and we
  have found no way to remove the headers there. Sending that address to your live domain
  (section 1) moves visitors on; it removes nothing. The last command in section 5 shows
  whether that address still sends them. If a `nel:` line, or a `report-to:` line that
  names `cf-nel`, is still there on your own domain after the rule, tell your assistant or
  ask Cloudflare Support. Cloudflare's support article describes a flag, `nel___enable`,
  that stops NEL being enabled on a zone.
  A Worker's version and Preview links (`workers.dev`) are outside your domain too, so this
  setting and rule can't reach them; the starter's `public/_headers` has a rule that does, and an
  older site needs it added (the check's Preview item tells you).
- [ ] **Bot Fight Mode: Off.**
  Your domain → Security → Settings → filter by **Bot traffic** → Bot fight mode.
  *Why:* Cloudflare says JavaScript detections come with it and can't be switched off.
  They add a script (`/cdn-cgi/challenge-platform/…`) to your pages and set the cookie
  `cf_clearance`; the bot score uses `__cf_bm`. A static site has little to protect from
  bots. The trade-off: simple bots are no longer challenged, so more of them reach your
  site, and on a Pages site each page view counts against the free daily Functions
  allowance (see Fail open).
- [ ] **Cloudflare Web Analytics: Off.** This is Cloudflare's own measurement, separate
  from any tool you chose for the site. Two places, check both:
  - Workers & Pages → your project → Metrics → Web Analytics. This is where you would
    switch it on, so it should offer **Enable**, not show data.
  - Web Analytics → Manage site → Disable. If your domain isn't listed there, there is
    nothing to disable.

  Cloudflare describes an "automatic setup" for sites that run through it, which adds a
  measurement script to your pages. After you disable it, deploy again and check the page
  source (section 5).

  Your traffic counts stay without it: your domain → **Analytics** → **Traffic**. On the
  Free plan it shows requests, bandwidth, unique visitors and up to five top countries, for
  at least the last 30 days, bots included
  ([Cloudflare's page](https://developers.cloudflare.com/analytics/account-and-zone-analytics/zone-analytics/),
  checked October 2026). Cloudflare counts them at its own servers from the requests it
  serves, with nothing added to your pages
  ([Cloudflare's analytics FAQ](https://developers.cloudflare.com/analytics/faq/about-analytics/):
  "All metrics reflect traffic proxied through the Cloudflare network"). The privacy page
  this kit writes says that Cloudflare gives you traffic statistics.
- [ ] **Email Address Obfuscation: Off.**
  Your domain → Security → Settings → filter by **Client-side abuse** → Email Address
  Obfuscation.
  *Why:* Cloudflare turns it on when you sign up. It rewrites the plain email addresses it
  finds in your pages, mail links included, and adds a script (`email-decode.min.js`). The
  kit already hides addresses.

## 4. Be found, by search engines and AI assistants

- [ ] **Crawler Hints: On.**
  Your domain → Caching → Configuration → Crawler Hints.
  Bing and the other search engines that use IndexNow hear about new and changed pages
  soon after. Google learns about changes another way, which `search-console-setup`
  covers. With a Bing Webmaster Tools account
  ([`search-console-setup`](../skills/search-console-setup/SKILL.md) walks you through it)
  you can watch the notifications arrive.
- [ ] **AI crawlers: allow.**
  Your domain → Security → Settings → filter by **Bot traffic** → **AI Crawler and Agent
  access policies** (called **Configure AI bot policies** until Cloudflare renamed it on 4
  November 2026) → set **Search**, **Agent** and **Training** each to **Allow (do not block)**.
  Search and Agent let assistants find and read your pages. Training means crawlers that
  gather text to train AI models: Allow is the kit's default, and opting out is your
  choice. Choose how with care. Since 15 September 2026, Cloudflare says, **Block** and
  **Block on pages with ads** on Training also apply to crawlers that serve both search and
  training, Googlebot, Bingbot and Applebot among them, "so either setting impacts search
  as well as training" ([Cloudflare](https://blog.cloudflare.com/accountable-mixed-use-ai-crawlers/)).
  To refuse training and stay in Google, Bing and Apple search, choose **Disallow** for
  Training (Cloudflare's blog calls it Disallow AI Training) and turn **Bot Preference Sync**
  on (below). Cloudflare says Disallow keeps the other training crawlers out, and Sync
  publishes a no-training preference in `robots.txt`; the kit has not tested how crawlers
  are treated under either. That file also shuts out two smaller search engines, Baidu and
  Petal (below). Bing does not read the preference yet. Microsoft's AI Preferences FAQ
  (https://www.bing.com/webmasters/help/new-ai-preferences-2t1cc16d, read 2026-11-09) says
  nothing changes today and that Microsoft starts honoring its new AI Training preference on
  1 February 2027; `NOARCHIVE` and `NOCACHE` stop counting for training after 1 March 2027.
  The `ai-seo` skill (Step 4) has the dates. A capture on a spare domain (9 November 2026)
  shows Cloudflare writes a `Content-Signal` line, not the form the FAQ documents: the file
  had no `__usage_ai-training` group and no Bing group, and the FAQ does not mention
  Content-Signal. To ask Bing not to train, add the FAQ's two lines to your site's own
  `robots.txt`; Microsoft honors them from 1 February 2027. Google's separate training switch,
  Google-Extended, is among the crawlers that file shuts out. The setup script warns when it finds Training on Block
  or Block on pages with ads, and says how to keep Disallow and when Sync is off.
  For new domains, Cloudflare recommends Allow for all three with Bot Preference Sync on,
  and, for a site with ads, Disallow for Training and Block on pages with ads for Agent.
  On a spare domain on 30 October 2026 the dashboard marked Allow as Recommended for all
  three and showed no older **Block AI bots** setting. Look at what yours shows; if it still
  shows Block AI bots, make sure it is Off.
  The same panel lists **Personal Agents**, assistants named one per line: set each to
  **Allow**, as for Agent. Cloudflare also has one **Block Crawler** switch per crawler, at
  Your domain → **AI Crawl Control** → **Security**, Googlebot and BingBot among them: tick
  **Show inactive crawlers** and keep every switch off, unless you chose to block that
  crawler. Its name says it blocks that crawler, a search engine's included.
  The setup script sets each Personal Agent Cloudflare lists to the API's `disabled` as
  well, through the API, because changing the Agent policy alone leaves them as they were (a
  capture on 9 November 2026). The kit has not looked at them in the dashboard, so it says
  only that the API reads `disabled`.
  Three more switches can keep AI crawlers out. Set each to off, with the one exception
  under Bot Preference Sync:
  - **Bot Preference Sync: Off, unless you chose Disallow for Training.** Same place:
    AI Crawler and Agent access policies → **Enable Bot Preference Sync**. This is Cloudflare's managed
    `robots.txt`: it puts Cloudflare's own lines in front of your file, or writes a file if
    you have none. The file the kit made already says who may read your site. Choosing
    Disallow does not turn this switch on: on a spare domain (30 October 2026), Training on
    Disallow with the switch off left `robots.txt` as it was. With it on, Cloudflare added
    `Content-Signal: search=yes,ai-train=no,use=reference` under `User-agent: *` and
    `Disallow: /` for about thirty training crawlers, among them GPTBot, ClaudeBot, CCBot,
    Google-Extended and Applebot-Extended, and also Baiduspider and PetalBot, the crawlers
    of Baidu's and Huawei's Petal search. Googlebot, Bingbot and Applebot were not named. So
    if your customers search with Baidu or Petal, keep that in mind. Cloudflare's settings
    page lists a setting called **Instruct AI bot traffic with robots.txt** and links it to
    the documentation page for this switch. Section 5 shows the file.
  - **AI Labyrinth: Off.** Your domain → Security → Settings → filter by **Bot traffic** →
    **AI Labyrinth**. It adds invisible links to your pages that lead AI crawlers which
    ignore crawl rules and crawl without permission into an endless maze. Cloudflare says
    only bots see the links and they don't affect your search ranking. Off is the kit's
    choice: the file the kit made lets every crawler in, and we would rather your pages
    carry only links you wrote.
  - **Content bots: Off.** We found no page in Cloudflare's documentation that names this
    switch or says where it is in the dashboard (searched 14 October 2026). Cloudflare's
    API describes it as a rule that blocks automated traffic with low bot scores, apart
    from verified bots in safe categories, so it can also refuse an AI crawler. If your
    **Bot traffic** list shows a switch for content bots, turn it off. If not, ask your
    assistant to read it through the API (section 6).

## 5. Check your work

Run these once your own domain serves this site: the production deployment shows
**Active** (your Worker or project → Deployments), the custom domain is Active, and
`https://yourdomain.com/build.txt` shows the current build. Earlier, the live domain
serves the previous deployment or an error, and the kit's notes describe such a 404 being
cached at Cloudflare's edge ("Never request a page on the live domain before its build is
Active" in [`PUBLISHING.md`](../skills/new-website/templates/PUBLISHING.md)). Don't run
them earlier. Replace `yourdomain.com` with your domain. On a Pages site, also replace `yourproject` with your Pages
project's own address, the first part of its `.pages.dev` address as Cloudflare shows it on the project's page (not always the project's name). Before you trust any answer,
make sure the domain in the command is yours: a placeholder left in can reach a stranger's
site and print a clean-looking 200, and the robots.txt below must be your own file. An
empty answer is never a pass either: it means curl could not reach the site. Your
assistant can run them; on Windows use Git Bash or WSL. A script runs all of them at once,
and lists the items that only the dashboard shows
([`CLOUDFLARE_CHECK.md`](../skills/new-website/references/CLOUDFLARE_CHECK.md) says how).

```bash
curl -sI "https://yourdomain.com/?cb=$(date +%s)" | grep -iE '^(HTTP/|nel:|report-to:|strict-transport-security:|set-cookie:)'
```

You want a 200 status line (`HTTP/2 200`, or `HTTP/1.1 200 OK` on an older curl) and
nothing else until you switch HSTS on (section 2). A 3xx status line is not the 200 you want:
find out what answers with it, and why, before you trust the rest. A `nel:` line
means NEL is still on, and so does a `report-to:` line that names `cf-nel`. A `report-to:`
line that sends to an address on `csp-reporting.cloudflare.com`, or to an address on
your own domain whose path is `/cdn-cgi/script-monitor/report` (section 3, step 3), is
Cloudflare's script monitor (section 3, step 5), and a clean answer does not show it is
off. A `report-to:`
line of your own is yours to judge. A `set-cookie:` line means
something is setting a cookie: tell your assistant. Once HSTS is on you also want a
`strict-transport-security:` line with `max-age=` followed by the seconds for the months
you chose (for six months we saw 15552000), with `; includeSubDomains` after it only if you
turned that option on. This check can't see cookies a browser receives only after it runs a
script, such as `cf_clearance`; the source search below covers that.

```bash
curl -s https://yourdomain.com/robots.txt
```

You want your own file: the starter's begins `User-agent: *` and ends with a `Sitemap:`
line that names your own domain, not the starter's `example.com`. It should have no
AI-crawler `Disallow` lines you didn't write, other than ones from a policy you set to
block or disallow. If Cloudflare's own lines for AI crawlers show and you didn't ask for
them, tell your assistant: Cloudflare can add a managed `robots.txt` (Bot Preference Sync,
section 4).

```bash
curl -sI http://yourdomain.com/ | grep -iE '^(HTTP/|location:)'
```

You want a redirect (301 or 308) and a `location:` line that starts
`https://yourdomain.com/`. The slash matters: `https://yourdomain.com.au/` is a different
site. A status line with no `location:` line means there is no redirect.

On a Pages site only, the same check on its `pages.dev` address (a Worker has none to check):

```bash
curl -sI "https://yourproject.pages.dev/?cb=$(date +%s)" | grep -iE '^(HTTP/|location:|nel:|report-to:)'
```

Run this one on a Pages site only, after you set `CANONICAL_URL` and published again (section 1). You want a
301 and a `location:` line that starts `https://yourdomain.com/`. A 200 means one of: the
variable isn't under Production, it is misnamed, the deployment is older than the variable,
the site predates the redirect, the value isn't one the redirect accepts (it must start
`https://`, must not be a pages.dev address and must not have an empty part such as
`example..com`), or the day's Functions allowance ran out and Fail open is serving the
files without the redirect until midnight UTC. If `nel:` or `report-to:` lines show on
this address, the rule in section 3 doesn't reach it: that address belongs to Cloudflare,
not to your domain. Tell your assistant; we have found no way to remove them there.

- **No scripts you didn't add:** open your home page, view the source, and search for
  `cdn-cgi`, `email-decode` and `cloudflareinsights`. None should be there.
  `cdn-cgi/challenge-platform` is Bot Fight Mode, `email-decode` is email obfuscation,
  `cloudflareinsights` is Web Analytics.
- **TLS:** run your domain through ssllabs.com/ssltest. TLS 1.0 and 1.1 should say "No".
- **No outside check exists** for Crawler Hints (Caching → Configuration) or, on a Pages site,
  Fail open (your project → Settings → Runtime). Look at both in the dashboard.

**Read in the dashboard.** No outside check sees these five places either. Read them as soon as
your domain is on Cloudflare; the launch check (`website-launch-check`) asks you for them. Seen
on a free-plan domain on 9 November 2026: Cloudflare moves these pages, so if one has moved,
look for its name.

1. **Bot Fight Mode and AI Labyrinth:** Your domain → Security → Settings, the **Bot traffic**
   group. Both off (section 3, "Bot Fight Mode: Off"; section 4, "AI Labyrinth: Off").
2. **AI crawler policies:** same group → **AI Crawler and Agent access policies**: Search,
   Agent, Training, each Personal Agent and **Enable Bot Preference Sync**, as section 4's
   "AI crawlers: allow" says.
3. **Per-crawler blocks:** Your domain → **AI Crawl Control** → **Security**, with **Show
   inactive crawlers** ticked: every **Block Crawler** switch off (section 4).
4. **Security rules:** Your domain → Security → **Security rules**. Every rule in every section
   (Custom rules, Rate limiting rules, Managed rules, IP access rules), with its name, its
   action, what it matches and what it applies to. The kit sets none of them: know each one and
   whose it is. A rule whose **Applies to** reads "All websites in account" is, by that label,
   for every site in your account, whichever site it was made for. Cloudflare's own notes on the page, such as "Cloudflare
   default protection applied" under Response rules, stay as they are.
5. **Tokens, once launch day's work is done:** My Profile → **API Tokens**
   (`https://dash.cloudflare.com/profile/api-tokens`), and Manage account → **Account API
   tokens**. Each token has a dot: green Active, orange Expires soon, red Expired. Every token
   made for this site's setup or launch day should be gone; an expired one stays in the list
   until you delete it (⋯ → Delete, section 6).

Not covered here: DNS and email records (see "Going live" in
[`CLOUDFLARE_FIRST_DEPLOY.md`](../skills/new-website/references/CLOUDFLARE_FIRST_DEPLOY.md))
and protecting your Cloudflare account (your site's `SETUP.md`).

## 6. Let your assistant do it: one short-lived token

Most of sections 1 to 4 are settings an assistant can change for you through Cloudflare's
API. A token only gives permission: the changes happen when your assistant makes the API
calls, one at a time. If you would rather not click through the dashboard, make one token
and hand it to your assistant for the day you set the site up. If the day the site goes live
falls inside the token's life, the same token serves that day too; otherwise make a second
one with the same rows. Delete each token once its work is done. HSTS is not part of either day: switch it on
a few days after go-live (section 2), with another token or by hand. Setting `CANONICAL_URL` waits too, until your own domain serves the site (section
1).

**Make the token.** My Profile → API Tokens → **Create Token**, then **Start from scratch** →
**Start with an Account policy**, and **Add new policy** for a Zone policy. Add these
permission rows, each set to **Edit** except the Zone → Read row (a read-only token can
look but not change anything):

| Permission row | What it lets the assistant set |
|---|---|
| Zone → Zone Settings → Edit | Always Use HTTPS, Minimum TLS Version, Email Address Obfuscation, the NEL switch |
| Zone → Transform Rules → Edit | the rule that removes the NEL headers |
| Zone → Bot Management → Edit | Bot Fight Mode, the AI crawler policies and the three switches after them (`bot_preference_sync_enabled`, `crawler_protection`, `content_bots_protection`), all on Cloudflare's [Bot Management update](https://developers.cloudflare.com/api/resources/bot_management/methods/update/) call |
| Zone → DNS → Edit | the verification records of Google and Bing, and, when your domain is attached, the record that points it at the project |
| Zone → Zone → Read | finding your domain by name |
| Account → Workers Scripts → Edit | reading your Worker's versions and domains, and on launch day attaching your domain to it. It reaches every Worker in the account |

**What it writes.** For the settings above, these are the fields and values the assistant
sends, and reads back afterwards. Each zone setting is its own call. The Bot Management fields
go in one call, which sends only the fields it changes, each only when it differs from what the
run read: `fight_mode`, the AI policies, `crawler_protection`, `content_bots_protection` and
`bot_preference_sync_enabled`, and, under `ai_agents`, each agent that is not yet `disabled`
(Cloudflare merges that map per agent). It leaves every other field out, `is_robots_txt_managed`
among them (Cloudflare refused it as `true` beside `cf_robots_variant` `policy_only`, code
10400). Cloudflare's docs show PUTs of one or two fields as valid. No capture shows
a top-level field left out of a PUT keeping a value that differs from the zone's starting value:
`bot_preference_sync_enabled` (`true`, T2-061) and `is_robots_txt_managed` (`false`, T4-002) were
left out holding the values the zone already had before any write, which a reset would also give
(only the `ai_agents` map is captured as merged per agent). So for `enable_js`,
`cf_robots_variant` and the fields a run does not change, keeping is not yet shown on a zone.
The read-back compares each field with what the run first read, so a reset of a field that held a
non-default value marks the Bot Management lines it wrote "by hand", names the field and ends the
run with status 1; a reset of a field that held its default shows nothing.

| Setting | API field | Value |
|---|---|---|
| Always Use HTTPS | zone setting `always_use_https` | `"on"` |
| Minimum TLS Version | zone setting `min_tls_version` | `"1.2"` |
| Email Address Obfuscation | zone setting `email_obfuscation` | `"off"` |
| Network Error Logging, the switch | zone setting `nel` | `{"enabled": false}` |
| Bot Fight Mode | Bot Management `fight_mode` | `false` |
| AI crawlers: each personal AI agent Cloudflare lists | Bot Management `ai_agents`, one entry per agent | `"disabled"` |
| AI crawlers: the AI bot policies, and the older Block AI bots | Bot Management `ai_search`, `ai_user`, `ai_training`, `ai_bots_protection` | `"disabled"` (no block) |
| AI Labyrinth | Bot Management `crawler_protection` | `"disabled"` |
| Content bots | Bot Management `content_bots_protection` | `"disabled"` |
| Bot Preference Sync | Bot Management `bot_preference_sync_enabled` | `false` |

If you chose Block or Disallow for Training on purpose, tell your assistant: it then leaves the
AI lines as they are (`--skip ai`). The setup script says what Block costs in search before
it asks.

Cloudflare documents these calls. We have run the Transform Rules call on live sites and
the Bot Management call on one spare domain, and we have not run any of them often, so for every call the
assistant should read each setting back, and you run section 5.
Bot Preference Sync is the field `bot_preference_sync_enabled`. A trial on that spare
domain (14 October 2026) set it with the Bot Management update call. With it on and
Training disallowed, Cloudflare put its own lines in front of the site's `robots.txt`; set
to off, the site's own file came back within seconds. A similar field,
`is_robots_txt_managed`, did not do that: the same call refused to set it to `true` (code
10400), and accepted it as `false`. The trial's record, with its captures by number, is in
`docs/reviews/SKILL-PLAN-cloudflare-setup.md` ("Seen in the second trial").

Then, next to **Include**, choose your account only in the Account policy (not All accounts),
and **Specific zone** and your domain in the Zone policy (Workers Scripts Edit covers every Worker
in the account, so give a site that shares its account with other Workers a separate account).
Under **Token expiration** choose **7 days** (the page starts on No expiration). Give it no start
date: a start date in the future makes every call fail with "Authentication error". Choose
**Continue to summary**, then **Create Token**, and copy it. Cloudflare shows it once.

**Hand it over safely.** The rules in `CLOUDFLARE_FIRST_DEPLOY.md` ("Assistant guardrails")
hold here too. Tell your assistant you have the token. It shows you where to put it: an
environment variable for the session, or a file the repository ignores. Don't paste it
into email, a document or a chat other people can read. Never commit it, and never put it
in a file the repository tracks or in the README. Ask the assistant to look before it
writes, to tell you each change before it makes it, and to read each setting back
afterwards. A rule must be added to the Transform Rules, never the list sent back whole:
the setup script adds one rule and sends the others nothing, and writes the whole list only
where the zone has none yet. On a Pages project, a change to one variable may replace the
project's others: it must list the variables before and after, and stop and tell you if
any is missing, because it may not be able to put them back. If the API refuses a setting
(some are limited to certain plans), or it can't be sure the project's other variables are
kept, do that item by hand from sections 1 to 4.

**Then check it yourself.** Before you delete the token, run the commands in section 5 and
look at the output. An API can say a setting is off while the site still sends the header,
as it did for NEL on the site we tried.

**What stays by hand:** Crawler Hints (the kit's notes say Cloudflare has no API for it),
the off switch for Cloudflare Web Analytics, the script monitor's switch (section 3, step
5; Cloudflare documents an API call for it, `PUT /zones/{zone_id}/page_shield`, which we
have not tried, so switch it by hand and count with the loop in step 5), and, on a Pages site, the Pages choice on the create screen if
you connect through Git.

**When it is done,** delete the token: My Profile → API Tokens → ⋯ → Delete. Then ask the
assistant for a short report: each setting, what it was, what it is now, and why.

---

Sources, read 2026-10-12: Cloudflare's
[Pages: create a project](https://developers.cloudflare.com/pages/get-started/git-integration/),
[Pages branch and build controls](https://developers.cloudflare.com/pages/configuration/branch-build-controls/),
[Always Use HTTPS](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/always-use-https/),
[Minimum TLS version](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/minimum-tls/),
[HSTS](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/http-strict-transport-security/),
[Network Error Logging](https://developers.cloudflare.com/network-error-logging/get-started/),
[turning NEL off](https://developers.cloudflare.com/support/network/understanding-network-error-logging/),
[Response Header Transform Rules](https://developers.cloudflare.com/rules/transform/response-header-modification/create-dashboard/),
[updating a ruleset](https://developers.cloudflare.com/ruleset-engine/rulesets-api/update/),
[Bot Fight Mode](https://developers.cloudflare.com/use-cases/application-security/bots/stop-malicious-bots/),
[JavaScript detections](https://developers.cloudflare.com/bots/additional-configurations/javascript-detections/),
[Cloudflare cookies](https://developers.cloudflare.com/fundamentals/reference/policies-compliances/cloudflare-cookies/),
[Web Analytics](https://developers.cloudflare.com/web-analytics/get-started/),
[Pages Web Analytics](https://developers.cloudflare.com/pages/how-to/web-analytics/),
[Email Address Obfuscation](https://developers.cloudflare.com/waf/tools/scrape-shield/email-address-obfuscation/),
[Crawler Hints](https://developers.cloudflare.com/cache/advanced-configuration/crawler-hints/),
[Block AI bots](https://developers.cloudflare.com/bots/additional-configurations/block-ai-bots/),
[managed robots.txt](https://developers.cloudflare.com/bots/additional-configurations/managed-robots-txt/),
[creating an API token](https://developers.cloudflare.com/fundamentals/api/get-started/create-token/),
[API token permissions](https://developers.cloudflare.com/fundamentals/api/reference/permissions/),
the API reference for [zone settings](https://developers.cloudflare.com/api/resources/zones/subresources/settings/methods/edit/),
[Bot Management](https://developers.cloudflare.com/api/resources/bot_management/methods/update/)
and [editing a Pages project](https://developers.cloudflare.com/api/resources/pages/subresources/projects/methods/edit/);
MDN's [Network Error Logging](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Network_Error_Logging)
and its [browser compatibility data](https://github.com/mdn/browser-compat-data/blob/main/http/headers/NEL.json);
[RFC 6797](https://www.rfc-editor.org/rfc/rfc6797) (HSTS) and
[§ 25 TDDDG](https://www.gesetze-im-internet.de/ttdsg/__25.html).
Read 2026-10-14, for the three AI switches in section 4: Cloudflare's
[AI Labyrinth](https://developers.cloudflare.com/bots/additional-configurations/ai-labyrinth/)
and [Security settings](https://developers.cloudflare.com/security/settings/) pages, and
the managed robots.txt page and the Bot Management API reference again.
Read 2026-10-14, for the script monitor in section 3: Cloudflare's client-side security
[how it works](https://developers.cloudflare.com/client-side-security/how-it-works/) and
[get started](https://developers.cloudflare.com/client-side-security/get-started/) pages,
and the Security settings page again. Read 2026-10-14 and again 2026-10-15, for steps 3
and 5: Cloudflare's client-side security
[settings reference](https://developers.cloudflare.com/client-side-security/reference/settings/).
Read 2026-10-15, for the monitor's API call in section 6: Cloudflare's API reference,
[Update client-side security settings](https://developers.cloudflare.com/api/resources/page_shield/methods/update/).
