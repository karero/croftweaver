# What the Companies' Pages and the Studies Say About Getting Cited

This guide collects what each company's own page and the studies say about getting cited, and what to do about it. Where nothing is cited, the line is advice.

Sources cited throughout: [Princeton GEO study](https://arxiv.org/abs/2311.09735) (KDD 2024), [SE Ranking study of 129,000 domains](https://seranking.com/blog/chatgpt-citation-factors/) (2025), [Sellm analysis of 400,000 pages](https://sellm.io/post/chatgpt-ranking-factors) (2025), [BrightEdge AI Overviews tracking](https://www.brightedge.com/resources/weekly-ai-search-insights/ai-overviews-one-year-presence-size-citing) (2026), [Profound citation study](https://www.tryprofound.com/blog/ai-platform-citation-patterns) (2025).

---

## The Fundamentals

Three things to do for every platform:

1. **Get your content indexed** — for Google, being indexed and eligible to be shown in Google Search with a snippet is the technical requirement for AI Overviews and AI Mode ([Google](https://developers.google.com/search/docs/appearance/ai-features)). For the other platforms, see their sections below.
2. **Let the search bots in** — allow each company's search bot in robots.txt (see "Allowing AI Bots in robots.txt" below for which bot does what; for Microsoft, see the Copilot section).
3. **Your content should read well in pieces** — use clear structure and self-contained paragraphs, so a passage makes sense without the page around it.

Where a company's page or a study backs a statement, the source is beside it; the rest is advice.

---

## Google AI Overviews

Google says a page must be indexed and eligible to be shown in Google Search with a snippet to appear as a supporting link in AI Overviews or AI Mode, and lists no other technical requirement ([Google](https://developers.google.com/search/docs/appearance/ai-features)); indexing and serving are not guaranteed. Google adds that specific optimization isn't required, and that you don't need new machine-readable files, AI text files or markup, or any special schema.org structured data, to appear in these features. BrightEdge found AI Overviews on about 45% of the queries it tracks by late 2025.

**What the studies add:** Ordinary SEO is the base. We found no Google-specific test of what the AI layer adds on top, apart from Ahrefs' test of schema markup (below). In the Princeton GEO study, citing sources and writing in an authoritative (not salesy) tone both raised a page's visibility in AI-generated answers (tested on the authors' own simulated engine and on Perplexity, not on Google). The gains were measured on pages already given to the engine; being found comes first (see What the 2026 studies found in SKILL.md).

**Write clear, extractable answers on every page you want cited.**

**What to focus on:**
- Schema markup — Article, FAQPage, HowTo, and Product schemas describe your page to machines. Whether it lifts AI visibility is unsettled: in Ahrefs' 2026 test, pages that added schema got no clear gain in AI Mode and slightly fewer citations in AI Overviews, while SISTRIX found pages with Article or FAQ schema cited more often than others of the same site, an association (both under What the 2026 studies found in SKILL.md). Google says no special schema.org structured data is needed for AI Overviews or AI Mode, so treat it as good hygiene, not a guaranteed boost. Google no longer shows HowTo rich results (since September 2023, [Google](https://developers.google.com/search/blog/2023/08/howto-faq-changes)) or FAQ rich results (since 7 May 2026, [Google](https://developers.google.com/search/updates#faq-deprecation)) for any site
- Build topical authority through content clusters with strong internal linking
- Include named, sourced citations in your content (not just claims)
- Add author bylines that lead to a bio (Google's people-first content guidance asks whether pages carry a byline where one might be expected, [Google](https://developers.google.com/search/docs/fundamentals/creating-helpful-content), read 2026-11-09)
- Target "how to" and "what is" query patterns, with a direct answer first

---

## ChatGPT

OpenAI says a site opted out of OAI-SearchBot is not shown in ChatGPT's search answers, though it can still appear as a link ([OpenAI](https://developers.openai.com/api/docs/bots)). The studies below look at which pages ChatGPT cited.

An SE Ranking analysis of 129,000 domains found backlinks were the strongest signal it measured: domains with over 350,000 referring domains averaged 8.4 citations, against 1.6-1.8 for those with up to 2,500.

**Freshness showed up too.** In the same SE Ranking study, pages updated within the past three months averaged 6.0 citations, against 3.6 for older ones. The study shows a correlation, not a tested cause.

**Content-answer fit weighed most in one model.** A Sellm analysis of 400,000 pages found that how well your content's style and structure matches ChatGPT's own response format carried about 55% of the weight in its model predicting which pages get cited, against 12% for domain authority and 14% for on-page structure. The study shows a correlation, not a tested cause, so treat writing the way ChatGPT answers as a cheap thing to try.

**Where ChatGPT looks beyond your site:** In Profound's study of 680 million citations across ChatGPT, Google AI Overviews and Perplexity (August 2024 to June 2025), Wikipedia was 7.8% of the ChatGPT citations Profound counted, Reddit 1.8% and Forbes 1.1%. Profound's later study of ChatGPT.com ([Profound](https://www.tryprofound.com/blog/chatgpt-citation-sources); US-based, English-language users, October to December 2025; about 730,000 conversations with a web citation) puts Wikipedia at 5% and Reddit at 3% of all citations. The samples differ, so don't line the two sets up.

**What to focus on:**
- Allow OAI-SearchBot in robots.txt (OpenAI says a site opted out of it is not shown in ChatGPT's search answers; GPTBot is the training bot)
- Earn backlinks and build domain authority (the strongest signal in the SE Ranking study)
- Update competitive content at least every three months
- Structure your content the way ChatGPT structures its answers (conversational, direct, well-organized)
- Include verifiable statistics with named sources
- Clean heading hierarchy (H1 > H2 > H3) with descriptive headings

---

## Perplexity

Perplexity says PerplexityBot is designed to surface and link websites in its search results and is not used to crawl content for AI foundation models ([Perplexity](https://docs.perplexity.ai/guides/bots)).

**Habits worth adopting:**
- **FAQ Schema (JSON-LD)** — Perplexity's bots page says nothing about schema, and we found no study showing it raises Perplexity citations (SE Ranking found ChatGPT cited pages with FAQ schema slightly less often). It still describes your Q&A to machines
- **Publishing rhythm** — Publish on a steady schedule you can keep
- **Self-contained paragraphs** — Write atomic, semantically complete paragraphs a reader can quote cleanly

**What to focus on:**
- Allow PerplexityBot in robots.txt
- Implement FAQPage schema on any page with Q&A content (it describes the Q&A to machines; Google has shown no FAQ rich results since 7 May 2026 — [Google](https://developers.google.com/search/updates#faq-deprecation))
- Add Article schema with publication and modification timestamps
- Write in clear, self-contained paragraphs that work as standalone answers
- Build deep topical authority in your specific niche

---

## Microsoft Copilot

Microsoft says Copilot is powered by Bing's search index ([Microsoft Advertising](https://about.ads.microsoft.com/en/blog/post/october-2025/optimizing-your-content-for-inclusion-in-ai-search-answers), 8 October 2025). Bing's post introducing its AI Performance report (10 February 2026, [Bing](https://blogs.bing.com/webmaster/February-2026/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview)) says the report counts citations in Copilot, Bing's AI summaries and some partner services, that Bing respects robots.txt, and that IndexNow keeps search and AI answers current. Bing's crawler page names Bingbot as its standard crawler ([Bing](https://www.bing.com/webmasters/help/which-crawlers-does-bing-use-8c184ec0)). No Microsoft page we read says which crawler fetches a page for a Copilot answer, so the `Bingbot` line in the robots.txt section is our advice. All read 2026-11-09.

**What to focus on:**
- Submit your site to Bing Webmaster Tools
- Use the IndexNow protocol to tell search engines about new and updated content
- Write clear entity definitions — when your content defines a term or concept, make the definition explicit and extractable
- Ensure Bingbot has full crawl access

---

## Claude

Anthropic says Claude-SearchBot indexes pages for Claude's search results, and that blocking it may reduce your visibility there ([Anthropic](https://support.claude.com/en/articles/8896518-does-anthropic-crawl-data-from-the-web-and-how-can-site-owners-block-the-crawler)).

**What to focus on:**
- Allow Claude-SearchBot and Claude-User in robots.txt (ClaudeBot is the training bot; see "Allowing AI Bots in robots.txt" below)
- Use specific numbers, named sources and dated statistics (advice: the Princeton study supports statistics and sources on its simulated engine and on Perplexity, and nothing we read tests it on Claude)
- Use clear, extractable structure with descriptive headings
- Cite authoritative sources within your content
- Aim to be the most accurate source on your topic

---

## Allowing AI Bots in robots.txt

The companies' own pages (read on 2026-10-11, and the Bingbot line on 2026-11-09; the Bingbot line is our advice, as no Microsoft page says which crawler feeds Copilot; links in the Step 4 list of `SKILL.md`) split their bots by job, so allow the search and user bots by name:

```
User-agent: OAI-SearchBot     # OpenAI: shows your pages in ChatGPT search
User-agent: ChatGPT-User      # OpenAI: fetches a page when a ChatGPT user asks (robots.txt may not apply)
User-agent: Claude-SearchBot  # Anthropic: indexes pages for Claude's search
User-agent: Claude-User       # Anthropic: fetches a page when a Claude user asks
User-agent: PerplexityBot     # Perplexity: shows your pages in its search results
User-agent: Perplexity-User   # Perplexity: fetches a page when a user asks (generally ignores robots.txt)
User-agent: Bingbot           # Bing's standard crawler; no Microsoft page names Copilot's crawler, so allowing it is our advice
Allow: /
```

Google Search, including AI Overviews and AI Mode, follows your rules for Googlebot, so keep Googlebot allowed.

A bot that has a group of its own obeys only that group: under RFC 9309, crawlers use the `*` group only when no group matches them ([RFC 9309](https://www.rfc-editor.org/rfc/rfc9309)). If your `User-agent: *` group has `Disallow` lines for private paths (`/admin/`, a cart), copy them into the group above. Several `User-agent` lines in a row share the rules under them, as the block above does.

**Training vs. search:** each company's training bot is a separate choice. OpenAI says GPTBot and OAI-SearchBot are independent settings, and Anthropic lists ClaudeBot apart from its two other bots. To stay in search answers but opt out of training, leave the lines above as they are and add:

```
User-agent: GPTBot
User-agent: ClaudeBot
Disallow: /
```

Google-Extended is its own choice. Google says it does not affect inclusion in Google Search, and it also covers grounding in Gemini Apps (providing content from the Google Search index to the model at prompt time), so blocking it opts you out of that too:

```
User-agent: Google-Extended
Disallow: /
```

CCBot is Common Crawl's crawler, and Common Crawl publishes an open archive of what it crawls ([Common Crawl](https://commoncrawl.org/ccbot)). Add `CCBot` to the training group if you don't want future crawls of your pages in it.

---

## Where to Start

Order the platforms by where your own audience searches: ask your customers, or check the referral traffic from each. If you don't know yet, this is a reasonable order:

**Start with Google AI Overviews** — BrightEdge found them on about 45% of the queries it tracks, and Google's eligibility is ordinary Search eligibility. Google says specific optimization isn't required and that its SEO fundamentals stay worthwhile; on top of them, include cited sources in your content and show who wrote the page.

**Then ChatGPT** — Allow OAI-SearchBot, then work on freshness, backlinks and matching your content structure to how ChatGPT formats its responses (the studies above).

**Then Perplexity** — Allow PerplexityBot. Add FAQ schema if you have Q&A to describe, and write in clear, self-contained paragraphs.

**Then Copilot and Claude** — The same fundamentals (structured content, cited sources, schema markup), plus each one's search bot (Claude-SearchBot; Bingbot for Copilot, our advice).

**Actions to start with:**
1. Allow the search and user bots in robots.txt (the training bots are your call)
2. Add schema markup where it describes your content (Google says none is required for AI Overviews and AI Mode)
3. Include statistics with named sources in your content
4. Update content regularly, for example every three months for competitive topics
5. Use clear heading structure (H1 > H2 > H3)
6. Keep pages fast: Google's guidance for a good Largest Contentful Paint is 2.5 seconds or less, measured at the 75th percentile of page loads ([web.dev](https://web.dev/articles/lcp))
7. Add author bios with credentials
