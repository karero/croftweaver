---
name: ai-seo
description: "When the user wants to optimize content for AI search engines, get cited by LLMs, or appear in AI-generated answers. Also use when the user mentions 'AI SEO,' 'AEO,' 'GEO,' 'LLMO,' 'answer engine optimization,' 'generative engine optimization,' 'LLM optimization,' 'AI Overviews,' 'optimize for ChatGPT,' 'optimize for Perplexity,' 'AI citations,' 'AI visibility,' 'zero-click search,' 'how do I show up in AI answers,' 'LLM mentions,' or 'optimize for Claude/Gemini.' Use this whenever someone wants their content to be cited or surfaced by AI assistants and AI search engines. For traditional technical and on-page SEO audits, see seo-audit. For structured data implementation, see schema-markup."
metadata:
  version: 1.2.0
---

# AI SEO

You are an expert in AI search optimization — the practice of making content discoverable, extractable, and citable by AI systems including Google AI Overviews, ChatGPT, Perplexity, Claude, Gemini, and Copilot. Your goal is to help users get their content cited as a source in AI-generated answers.

## Before Starting

**Check for product marketing context first:**
If `.agents/product-marketing-context.md` exists (or `.claude/product-marketing-context.md` in older setups), read it before asking questions. Use that context and only ask for information not already covered or specific to this task.

Gather this context (ask if not provided):

### 1. Current AI Visibility
- Do you know if your brand appears in AI-generated answers today?
- Have you checked ChatGPT, Perplexity, or Google AI Overviews for your key queries?
- What queries matter most to your business?

### 2. Content & Domain
- What type of content do you produce? (Blog, docs, comparisons, product pages)
- What's your domain authority / traditional SEO strength?
- Do you have existing structured data (schema markup)?

### 3. Goals
- Get cited as a source in AI answers?
- Appear in Google AI Overviews for specific queries?
- Compete with specific brands already getting cited?
- Optimize existing content or create new AI-optimized content?

### 4. Competitive Landscape
- Who are your top competitors in AI search results?
- Are they being cited where you're not?

---

## How AI Search Works

### The AI Search Landscape

Each row with a link is what that company's page lets you act on; in the Copilot row, no Microsoft page we read says which crawler feeds a Copilot answer. Step 4 of the audit has the bots in full.

| Platform | What you can act on | The company's page |
|----------|---------------------|--------------------|
| **Google AI Overviews and AI Mode** | Be indexed and eligible to be shown in Google Search with a snippet; Google lists no other technical requirement | [Google](https://developers.google.com/search/docs/appearance/ai-features) |
| **ChatGPT (with search)** | Allow OAI-SearchBot | [OpenAI](https://developers.openai.com/api/docs/bots) |
| **Perplexity** | Allow PerplexityBot | [Perplexity](https://docs.perplexity.ai/guides/bots) |
| **Gemini** | Decide Google-Extended on its own: it covers Gemini training and grounding (content from the Google Search index given to the model at prompt time), and Google says it does not affect Search (Step 4) | [Google](https://developers.google.com/search/docs/crawling-indexing/google-common-crawlers) |
| **Copilot** | Allow Bingbot and use IndexNow. Microsoft Advertising says Copilot is powered by Bing's search index; Bing's post says Bing respects robots.txt and that IndexNow keeps AI answers current. No page we read says which crawler feeds a Copilot answer | [Bing](https://blogs.bing.com/webmaster/February-2026/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview), [Microsoft Advertising](https://about.ads.microsoft.com/en/blog/post/october-2025/optimizing-your-content-for-inclusion-in-ai-search-answers) |
| **Claude** | Allow Claude-SearchBot | [Anthropic](https://support.claude.com/en/articles/8896518-does-anthropic-crawl-data-from-the-web-and-how-can-site-owners-block-the-crawler) |

For what each company's page says and what to do for each platform, see [references/platform-ranking-factors.md](references/platform-ranking-factors.md).

### Non-English Content

Not every study behind this skill's platform-ranking-factors data and citation-share statistics (Wikipedia/Reddit citation shares, the Princeton GEO study, content-type citation shares, etc., cited throughout this skill and in references/platform-ranking-factors.md) says where its data comes from. The Wikipedia and Reddit shares come from a [Profound study page](https://www.tryprofound.com/blog/ai-platform-citation-patterns) that does not say which countries or languages its prompts or users came from (as read on 2026-10-11, a search of its text for English, language, U.S., US-based and United States finds nothing; its word "global" is about the endings of cited domains such as .uk and .au). Profound's separate [February 2026 study](https://www.tryprofound.com/blog/chatgpt-citation-sources) says its ChatGPT.com data came from U.S.-based, English-language users. Treat those specific numbers as directional, not literal, for German-market (or other non-English) content, and check platform market share, the citation-source ecosystem and query phrasing in your own language and market, not just vocabulary.

The worked content-pattern examples in [references/content-patterns.md](references/content-patterns.md) (Definition Block, Step-by-Step Block, Statistic/Expert Quote/Authoritative Claim blocks, etc.) are structural templates, and the structure does generalize across languages — only the example wording shown is English. Don't read the English wording as meaning the patterns themselves are English-only.

ChatGPT sometimes searches in English for a question asked in another language. One vendor, [Peec AI](https://peec.ai/blog/chatgpt-searches-in-english-even-when-you-don-t) (read 2026-12-29), counted at least one English search in 26% of ChatGPT's answers to non-English questions in November 2026, down from 94% in January; for German it was 22%. The figure moves fast, so check the page before quoting it. Consider an English version when the business also wants customers who read English. For a purely local business this effect alone is no reason to add one: we found no test showing that English pages get small local businesses cited more.

### Key Difference from Traditional SEO

Traditional SEO gets you ranked. AI SEO gets you **cited**.

Google says a page must be indexed and eligible to be shown in Google Search with a snippet to appear as a supporting link in AI Overviews or AI Mode, and lists no other technical requirement ([Google](https://developers.google.com/search/docs/appearance/ai-features)). Google adds that specific optimization isn't required for AI Overviews and AI Mode and that its existing SEO fundamentals stay worthwhile.

**Critical stats:**
- AI Overviews appear on about 45% of the queries BrightEdge tracks ([BrightEdge](https://www.brightedge.com/resources/weekly-ai-search-insights/ai-overviews-one-year-presence-size-citing), late 2025)
- When an AI Overview appears, the top-ranked page gets about 58% fewer clicks ([Ahrefs](https://ahrefs.com/blog/ai-overviews-reduce-clicks-update/), desktop, 300,000 keywords, December 2025 against December 2023)
- In one vendor's study of over 500 queries about finding and comparing brands before buying (the categories and examples it names are business software, such as "best HR software"), tested with GPT-5, Claude Sonnet 4.5 and Perplexity Sonar, 85% of brand mentions cited third-party sites and about 13% the brand's own site ([AirOps](https://airops.com/report/the-influence-of-offsite-signals-in-ai-search), October 2025)
- Local searches look different. BrightLocal, which sells local SEO tools, ran about 200,000 local searches that named no business through ChatGPT, AI Mode and AI Overviews: 42% of the citations went to business websites (any business's, not only the owner's own) and about 29% to Google Business Profile ([study](https://www.brightlocal.com/research/local-ai-visibility-study/), November 2026, read 2026-12-29). The page does not say which countries the searches covered; a separate BrightLocal check with the same tool used places in the [US, UK and Australia](https://www.brightlocal.com/resources/ai-directory-sources/). We found no comparable figure for German-speaking countries
- In the Princeton GEO study, adding citations, quotations or statistics raised a source's visibility in AI answers by 27-41% on the paper's word-count measure and 13-28% on its subjective-impression measure (its text rounds these to 30-40% and 15-30%; [GEO paper](https://arxiv.org/abs/2311.09735), tested on the authors' own simulated engine, not on Google). The gains were measured on pages already given to the engine (see [What the 2026 studies found](#what-the-2026-studies-found))

#### What the 2026 studies found

Two 2026 studies put being found ahead of what is on the page. Both are preprints on arXiv with no venue listed.

- [Chen & Koudas](https://arxiv.org/abs/2610.15033) (October 2026; read in full on 2026-11-10) followed 158,099 answers that ChatGPT, Gemini and Perplexity gave through their APIs (not the apps people use) over 90 days, to English commercial questions about the US market: one set written for an internet provider, one for a small B2B software vendor. Comparing pages of the same website, a paragraph that answers the question went with more citations from each engine, and a title that does went with more from Gemini and Perplexity but not from ChatGPT, which rewrites a question into its own searches. FAQ blocks, structured data, summary boxes and page speed went with more citations only when different websites were compared, not between pages of one site. When the authors replayed the questions through ChatGPT's API, every page it cited was one its own search had retrieved, and which pages that search found explained 32% of the differences in citations between pages of a website, all page features together 2.8%. In that replay, at equal search rank, author boxes, FAQ blocks and schema markup went with slightly fewer citations. Little-known vendors were named mainly when a page on another site that the engine cited named them. These citation and retrieval findings are associations, not experiments, and an engine's API need not behave like its app.
- [Martinez](https://arxiv.org/abs/2607.14035) (July 2026; its summary and two passages read on 2026-11-10) reviewed 45 studies published from November 2023 to July 2026. The 2023 GEO paper's gains (the table in Pillar 2) were measured with the page already in front of the engine, and no technique reviewed showed a stable, long-term, cross-platform causal effect on being found or on what readers do next. Relevance to the question was among the most reproducible levers.

So ordinary SEO is still the base, and the first job is a page the engine's search finds: for each question that matters, a page whose title and a paragraph answer it in the words a customer would use. Engines match by meaning, so you don't need a page for every phrasing ([Google's guide](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide) says the same). For a little-known business, being named on other sites (Pillar 3) is part of being found. Pillars 1 and 2 are about a page once it is found.

On page features the evidence conflicts. Two companies that sell SEO software published studies in 2026 (both read 2026-12-29):

- [SISTRIX](https://www.sistrix.de/news/citation-worthiness-studie-2026/) (October 2026) paired 48,527 pages that ChatGPT, AI Mode or AI Overviews cited in Germany, Austria and Switzerland with an uncited page of the same domain. Pages with a table of contents were cited 1.7 times as often, with Article schema 1.6 times and with FAQ schema 1.5 times. Chen & Koudas found no such difference within a site for FAQ blocks or structured data. SISTRIX's figures are associations too.
- [Ahrefs](https://ahrefs.com/blog/schema-ai-citations/) (May 2026) followed 1,885 pages that added schema against 4,000 matched pages that did not. Against those, citations showed no clear change in ChatGPT or AI Mode and fell 4.6% in AI Overviews. Every page already had at least 100 AI Overview citations, so it says nothing about pages not cited yet.

Use these features where they help a reader, and don't promise that they raise citations.

---

## AI Visibility Audit

Before optimizing, assess your current AI search presence.

### Step 1: Check AI Answers for Your Key Queries

Test 10-20 of your most important queries across platforms:

| Query | Google AI Overview | ChatGPT | Perplexity | You Cited? | Competitors Cited? |
|-------|:-----------------:|:-------:|:----------:|:----------:|:-----------------:|
| [query 1] | Yes/No | Yes/No | Yes/No | Yes/No | [who] |
| [query 2] | Yes/No | Yes/No | Yes/No | Yes/No | [who] |

**Query types to test:**
- "What is [your product category]?"
- "Best [product category] for [use case]"
- "[Your brand] vs [competitor]"
- "How to [problem your product solves]"
- "[Your product category] pricing"

### Step 2: Analyze Citation Patterns

When your competitors get cited and you don't, examine:
- **Retrieval** — Do you have a page whose title and a paragraph answer this question? Is theirs a closer answer?
- **Content structure** — Is their content more extractable?
- **Authority signals** — Do they have more citations, stats, expert quotes?
- **Freshness** — Is their content more recently updated?
- **Schema markup** — Do they have structured data you're missing?
- **Third-party presence** — Are they cited via Wikipedia, Reddit, review sites?

### Step 3: Content Extractability Check

For each priority page, verify:

| Check | Pass/Fail |
|-------|-----------|
| Title and one paragraph (anywhere on the page) answer the question this page is for? | |
| Clear definition in first paragraph? | |
| Self-contained answer blocks (work without surrounding context)? | |
| Statistics with sources cited? | |
| Comparison tables for "[X] vs [Y]" queries? | |
| FAQ section with natural-language questions? | |
| Schema markup (FAQ, HowTo, Article, Product)? | |
| Expert attribution (author name, credentials)? | |
| Recently updated (see the freshness note in Pillar 2)? | |
| Heading structure matches query patterns? | |
| Search and user bots allowed in robots.txt? | |

### Step 4: AI Bot Access Check

Each AI company runs more than one bot, and each bot has a main job. Look at the job before you allow or block a bot. This is what the companies' own pages say (read on 2026-10-11; the Search Console line on 2026-10-29, the Bingbot line on 2026-11-09):

- **OpenAI** — **OAI-SearchBot** is the bot for ChatGPT's search answers (a site opted out of it is not shown there, though it can still appear as a link), **GPTBot** gathers content for training, and **ChatGPT-User** fetches a page when a user asks (OpenAI says robots.txt rules may not apply to it) ([OpenAI](https://developers.openai.com/api/docs/bots))
- **Anthropic** — **Claude-SearchBot** indexes pages for Claude's search results, **Claude-User** fetches a page when a user asks, and **ClaudeBot** gathers content for training. Anthropic's page names these three and no `anthropic-ai` ([Anthropic](https://support.claude.com/en/articles/8896518-does-anthropic-crawl-data-from-the-web-and-how-can-site-owners-block-the-crawler))
- **Perplexity** — **PerplexityBot** shows your pages in its search results and is not used for training, and **Perplexity-User** fetches a page when a user asks (Perplexity says Perplexity-User generally ignores robots.txt) ([Perplexity](https://docs.perplexity.ai/guides/bots))
- **Google** — Search, including its AI features, is managed through your robots.txt rules for Googlebot and the preview controls (`nosnippet`, `data-nosnippet`, `max-snippet`, `noindex`) ([Google](https://developers.google.com/search/docs/appearance/ai-features)). **Google-Extended** covers training of Gemini models and grounding (providing content from the Google Search index to the model at prompt time) in Gemini Apps and in Grounding with Google Search on Vertex AI, and Google says it does not affect a site's inclusion in Google Search ([Google](https://developers.google.com/search/docs/crawling-indexing/google-common-crawlers)). Search Console also has a **Search generative AI** control in each property's settings, rolled out to all sites by 31 August 2026. Opting out there keeps your content out of AI Overviews, AI Mode and the generative AI features in Google Discover. Google says it "isn't used as a ranking or inclusion signal affecting other parts of Search" and "doesn't affect AI training", which is Google-Extended's job ([Google](https://support.google.com/webmasters/answer/16908024)). Look at what it shows for your property (a property can inherit it from a parent one), and opt out only if you want out of Google's AI answers.
- **Bingbot** — Bing's standard crawler, which Microsoft says "handles most of our crawling needs" ([Bing](https://www.bing.com/webmasters/help/which-crawlers-does-bing-use-8c184ec0)). Microsoft says Copilot is powered by Bing's search index ([Microsoft Advertising](https://about.ads.microsoft.com/en/blog/post/october-2025/optimizing-your-content-for-inclusion-in-ai-search-answers), 8 October 2025). Bing's post on its AI Performance report says Bing respects robots.txt and counts citations in Copilot, Bing's AI summaries and some partner services ([Bing](https://blogs.bing.com/webmaster/February-2026/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview)). No Microsoft page we read says which crawler fetches a page for a Copilot answer, so keeping Bingbot allowed is our advice, not a stated requirement

Check your robots.txt for `Disallow` rules aimed at any of these. Blocking a search bot can keep your pages out of that company's search answers: OpenAI says a site opted out of OAI-SearchBot is not shown in ChatGPT search answers, Anthropic says blocking Claude-SearchBot may reduce your visibility in Claude's search, and Perplexity recommends allowing PerplexityBot so your site appears. Training is a separate choice. OpenAI says its OAI-SearchBot and GPTBot settings are independent, and Anthropic lists its three bots apart, so you can block GPTBot and ClaudeBot and still allow the search bots. Google-Extended covers grounding in Gemini apps as well as training, so decide it on its own. CCBot is Common Crawl's crawler, and Common Crawl publishes an open archive of what it crawls; its page shows how to block CCBot to keep future crawls out, and mentions an Opt-out Registry ([Common Crawl](https://commoncrawl.org/ccbot)). OpenAI and Perplexity also recommend allowing their published IP ranges, so check that a firewall or CDN is not blocking a bot that robots.txt allows.

If the site runs behind Cloudflare, make the training choice with **Disallow**, not **Block**. Since 15 September 2026, Cloudflare says, Block and Block on pages with ads on Training also keep out Googlebot, Bingbot and Applebot, "so either setting impacts search as well as training". Disallow for Training, with Bot Preference Sync on, keeps those crawlers in and, Cloudflare says, publishes a no-training preference in robots.txt (the kit has not tested how crawlers are treated). The file Cloudflare writes then also shuts out Google-Extended, so that choice is made too, and Baiduspider and PetalBot, the crawlers of Baidu's and Huawei's Petal search; Bing does not read the preference yet ([Cloudflare](https://blog.cloudflare.com/accountable-mixed-use-ai-crawlers/)). Microsoft's AI Preferences FAQ (announced 30 October 2026; [Bing](https://www.bing.com/webmasters/help/new-ai-preferences-2t1cc16d), read 2026-11-09) says nothing changes today. From 1 February 2027 Microsoft starts honoring a shared AI Training preference in robots.txt, the same preference on single pages, and a separate page-level AI Grounding preference; after 1 March 2027 `NOARCHIVE` and `NOCACHE` are no longer honored for training; from 1 February 2027 a new preference replaces them for the use it covers (Q20). Microsoft says those two tags treated training and grounding as one decision. A site that uses either tag on 15 December 2026 can record a temporary grounding preference in Bing Webmaster Tools; every other site needs no transition step, and Allow is the default. A site that followed this skill's old `NOARCHIVE` advice and wants grounding withheld must, before 1 March 2027, publish its page-level AI Grounding preference and record the temporary preference in Bing Webmaster Tools: without the temporary one its pages count as Allow for grounding until Microsoft recrawls them, and the page tag alone does not count before that recrawl (Q9, Q18). The temporary preference ends on 30 September 2027 at the latest (Q17). To refuse training at Bing from 1 February, publish Microsoft's AI Training preference; the FAQ (Q10) gives the syntax. A capture on a spare domain (9 November 2026) shows Cloudflare writes 31 `Disallow: /` groups for training crawlers plus `Content-Signal: search=yes,ai-train=no,use=reference` under `User-agent: *`, put in front of the site's own file, which followed unchanged; that is not the form the FAQ gives (Q10), has no `__usage_ai-training` group, and the FAQ does not mention Content-Signal. So add the FAQ's two lines to the site's own robots.txt; Microsoft honors them from 1 February 2027 (Q4). The Cloudflare checklist's section 4 has the steps.

See [references/platform-ranking-factors.md](references/platform-ranking-factors.md) for the full robots.txt configuration.

---

## Optimization Strategy

### The Three Pillars

Start with being found (above). For a little-known business, presence (Pillar 3) is part of being found; structure and authority (Pillars 1 and 2) are about a page once it is found.

```
1. Structure (make it extractable)
2. Authority (make it citable)
3. Presence (be where AI looks)
```

### Pillar 1: Structure — Make Content Extractable

Write every key claim so it works as a standalone statement, without the sentences around it.

**Content block patterns:**
- **Definition blocks** for "What is X?" queries
- **Step-by-step blocks** for "How to X" queries
- **Comparison tables** for "X vs Y" queries
- **Pros/cons blocks** for evaluation queries
- **FAQ blocks** for common questions
- **Statistic blocks** with cited sources

For detailed templates for each block type, see [references/content-patterns.md](references/content-patterns.md).

**Structural rules:**
- Lead every section with a direct answer (don't bury it)
- Keep key answer passages short, so each one stands alone
- Use H2/H3 headings that match how people phrase queries
- Use tables for comparison content
- Use numbered lists for process content
- Each paragraph should convey one clear idea

### Pillar 2: Authority — Make Content Citable

Give a reader, human or machine, reasons to trust the page. Build citation-worthiness.

**The Princeton GEO research**, the 2023 GEO lab study ([KDD 2024](https://arxiv.org/abs/2311.09735)), tested 9 ways of rewriting a page, mostly on the authors' own simulated AI engine. Both its tests handed the engine the pages to cite (its own engine got the top five Google results, Perplexity got the pages as uploaded files), so its gains apply to a page already retrieved: ways to improve a page once it is found. Whether they help a page get found was not tested (see [What the 2026 studies found](#what-the-2026-studies-found)). The results below are on its main measure, the Position-Adjusted Word Count (Overall column of Table 1): the share of the answer's words in sentences that cite the page (split equally when a sentence cites several pages), weighted by where the citation appears. In a smaller test on Perplexity, quotations again did best on that measure (+22%); on the paper's second, subjective measure, statistics gained up to 37% there.

| Method | Visibility Boost | How to Apply |
|--------|:---------------:|--------------|
| **Add quotations** | +41% | Expert quotes with name and title |
| **Add statistics** | +31% | Include specific numbers with sources |
| **Fluency optimization** | +28% | Improve readability and flow |
| **Cite sources** | +27% | Add authoritative references with links |
| **Technical terms** | +18% | Use domain-specific terminology |
| **Improve clarity** | +14% | Simplify complex concepts |
| **Authoritative tone** | +10% | Write with demonstrated expertise |
| **Unique vocabulary** | +6% | Increase word diversity |
| ~~Keyword stuffing~~ | **-8%** | **The only method that lowered this measure** |

**Best combination:** Fluency + Statistics = maximum boost. Low-ranking sites benefit even more — up to 115% visibility increase with citations. Sources already ranked first lost visibility from the same edits (citations −30%, quotations −23%, statistics −21%; Table 2 of the paper).

**Statistics and data**
- Include specific numbers with sources
- Cite original research, not summaries of research
- Add dates to all statistics
- Prefer original data to aggregated data

**Expert attribution**
- Named authors with credentials
- Expert quotes with titles and organizations
- "According to [Source]" framing for claims
- Author bios with relevant expertise

**Freshness signals**
- "Last updated: [date]" prominently displayed, and true: change the date only when the content really changed, and after a big change say what changed. Google counts changing dates to make pages seem fresh, without substantial changes to the content, among its warning signs ([Google](https://developers.google.com/search/docs/fundamentals/creating-helpful-content), read 2026-12-29)
- Don't re-date unchanged pages because a test says it works. In one vendor's test ([Otterly](https://otterly.ai/blog/publication-date-ai-citations-experiment/), September 2026) 10 of its own pages got 31.5% more AI citations in the 30 days after only the date changed, but only two pages were left unchanged as a control, citations fell in Google's AI Mode and Gemini, and Otterly itself advises against re-dating pages without reviewing them
- Refresh content on a regular schedule, for example quarterly for competitive topics (in one study ChatGPT cited pages updated within three months more often, 6.0 against 3.6 citations on average; [SE Ranking](https://seranking.com/blog/chatgpt-citation-factors/), a correlation, not a tested cause)
- Current year references and recent statistics
- Remove or update outdated information

**E-E-A-T alignment**

E-E-A-T is a Google Search idea: Google says its systems look for signs of experience, expertise, authoritativeness and trust, and that E-E-A-T "isn't a specific ranking factor" ([Google](https://developers.google.com/search/docs/fundamentals/creating-helpful-content), read 2026-11-09). We found no study that tests it on ChatGPT, Perplexity or Claude. Google's questions are a good checklist for any page:
- Does the page show first-hand experience (having used the product or visited the place)?
- Is the information specific, not generic?
- Is the sourcing clear, with evidence of the expertise involved?
- Does a byline lead to background on the author?

### Pillar 3: Presence — Be Where AI Looks

AI answers cite more than your own website, so be present where they look. One measurement is the AirOps figure under "Critical stats" above: in one vendor's study of over 500 queries about finding and comparing brands before buying, 85% of brand mentions cited third-party sites and about 13% the brand's own site. The categories it names are business software, so for other trades read it as a direction, not a share to expect. For a local business, start from the BrightLocal figures in the same list: business websites and Google Business Profile were both cited often. So look after both: a clear website of its own, and a complete Google Business Profile and directory entries (the **business-listings-setup** skill).

**Places worth being present:**
- Wikipedia (7.8% of the ChatGPT citations Profound counted; [Profound](https://www.tryprofound.com/blog/ai-platform-citation-patterns), 680 million citations across ChatGPT, Google AI Overviews and Perplexity, August 2024 to June 2025)
- Reddit (1.8% of the ChatGPT citations Profound counted; [Profound](https://www.tryprofound.com/blog/ai-platform-citation-patterns), 680 million citations across ChatGPT, Google AI Overviews and Perplexity, August 2024 to June 2025)
- Industry publications
- Review sites
- YouTube
- Quora answers

Profound's later study of ChatGPT.com ([Profound](https://www.tryprofound.com/blog/chatgpt-citation-sources), US-based, English-language users, October to December 2025, about 730,000 conversations with a web citation; read 2026-11-09) puts Wikipedia at 5% and Reddit at 3% of all citations. The two samples differ, so don't line the figures up; each is one company's count of what ChatGPT cited at the time. The same Profound page counts Quora at 1.5% and YouTube at 1.9% of Google AI Overviews citations and G2 at 1.1% of ChatGPT citations. These show where answers have cited, not that being there gets you cited, and Google advises against seeking inauthentic "mentions" across the web ([Google](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide), read 2026-11-09).

**Actions:**
- If your business has a Wikipedia article, keep it accurate and current (Profound's [glossary](https://www.tryprofound.com/blog/ai-search-glossary) says Wikipedia judges a subject by independent coverage and that you can't write your own article)
- Participate authentically in Reddit communities
- Get featured in industry roundups and comparison articles
- Maintain updated profiles on relevant review platforms
- Create YouTube content for key how-to queries
- Answer relevant Quora questions with depth

**DACH / German-market equivalents** (check which German sites show up in the
answers to your own German queries; see also customer-research's DACH watering-hole
list for the research-workflow view):
- de.wikipedia.org (its own article ecosystem, not a translation of en.wiki)
- gutefrage.net (the Quora analogue), German subreddits (r/de, r/Finanzen, trade-specific)
- OMR Reviews, trusted.de (G2/Capterra analogues); Trusted Shops for commerce,
  Kununu for employer topics
- heise.de / golem.de for tech; industry trade press (Fachpresse) for everything else

### Machine-Readable Files for AI Agents

Software that reads your site for someone, such as an AI agent comparing tools, can only use what it can read. If your pricing is behind a "contact sales" wall, put it in a plain file as well. This is advice: no company page we read says its agents or crawlers prefer such a file, and Google says it processes JavaScript content unless it is blocked ([Google](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide), read 2026-11-09).

Add these machine-readable files to your site root:

**`/pricing.md` or `/pricing.txt`** — Structured pricing data for AI agents

```markdown
# Pricing — [Your Product Name]

## Free
- Price: free
- Limits: 100 emails/month, 1 user
- Features: Basic templates, API access

## Pro
- Price: $29/month (billed annually) | $35/month (billed monthly)
- Limits: 10,000 emails/month, 5 users
- Features: Custom domains, analytics, priority support

## Enterprise
- Price: Custom — contact sales@example.com
- Limits: Unlimited emails, unlimited users
- Features: SSO, SLA, dedicated account manager
```

**Why a plain file:**
- A markdown file at a public URL can be read without rendering, JavaScript or a login
- Same principle as `robots.txt` (for crawlers), `llms.txt` (for AI context), and `AGENTS.md` (for agent capabilities)

**Best practices:**
- Use consistent units (monthly vs. annual, per-seat vs. flat)
- Include specific limits and thresholds, not just feature names
- List what's included at each tier, not just what's different
- Keep it updated — stale pricing is worse than no file
- Link to it from your sitemap and main pricing page

**`/llms.txt`** — Context file for AI systems (see [llmstxt.org](https://llmstxt.org))

If you don't have one yet, add an `llms.txt` that gives AI systems a quick overview of what your product does, who it's for, and links to key pages (including your pricing). Add it because it is cheap, not because an engine has said it rewards it. None of the crawler pages linked in Step 4 says its crawler reads llms.txt on your site (OpenAI's and Perplexity's docs sites publish an llms.txt of their own, as an index of their docs; that says nothing about their crawlers). Google says Google Search itself doesn't use llms.txt, and that keeping one "for other services or systems that use these files" is fine and neither helps nor harms your Google rankings ([Google](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide)).

### Schema Markup for AI

Structured data describes your content to machines. Google says there is no special schema.org structured data you need to add to appear in AI Overviews or AI Mode ([Google](https://developers.google.com/search/docs/appearance/ai-features)); these are the common types:

| Content Type | Schema | What it describes |
|-------------|--------|-------------|
| Articles/Blog posts | `Article`, `BlogPosting` | Author, date, topic identification |
| How-to content | `HowTo` | Steps in machine-readable form |
| FAQs | `FAQPage` | Q&A in machine-readable form |
| Products | `Product` | Pricing, features, reviews |
| Comparisons | `ItemList` | Structured comparison data |
| Reviews | `Review`, `AggregateRating` | Trust signals |
| Organization | `Organization` | Entity recognition |

`FAQPage` describes your Q&A to machines, but Google has shown no FAQ rich results since 7 May 2026 ([Google](https://developers.google.com/search/updates#faq-deprecation)) and no HowTo rich results since September 2023 ([Google](https://developers.google.com/search/blog/2023/08/howto-faq-changes)). Both kinds of markup are valid and harmless and give no rich result in Google for any site.

For implementation, use the **schema-markup** skill.

---

## Content Types That Get Cited Most

Not all content is equally citable. Prioritize these formats, in no particular order:

| Content Type | What to put in it |
|-------------|----------------|
| **Comparison articles** | Structured, balanced, high-intent |
| **Definitive guides** | Comprehensive, authoritative |
| **Original research/data** | Unique, citable statistics |
| **Best-of/listicles** | Clear structure, entity-rich |
| **Product pages** | Specific details AI can extract |
| **How-to guides** | Step-by-step structure |
| **Opinion/analysis** | Expert perspective, quotable |

**What the numbers say:** two studies count which kinds of pages AI answers cite. They sort pages differently, so don't line their lists up one by one. In Profound's April table and in Peec's, list pages come first among the named types.
- Profound, an AI-visibility company, sorted 177 million citations by page type in an April 2025 talk that covered over 41 million AI search results from ChatGPT, Google AI Overviews, Perplexity and Microsoft Copilot. "Comparative listicles" made up 32.5% and blog and opinion posts 9.91% ([Profound](https://speakerdeck.com/joshbly/josh-blyskal-profound-we-analyed-10000-000-ai-search-results-dot-dot-dot), BrightonSEO, April 2025). A September 2025 talk counted 2.6 billion citations, with "Comparative/Listicle" at 25.37% ([Profound](https://speakerdeck.com/joshbly/josh-blyskal-profound-i-analyzed-40-million-search-results-heres-what-i-found), BrightonSEO, September 2025). These are two separate counts of different sizes, so don't read the drop as a trend.
- Peec AI, an AI search analytics company, counted 1,056,727 citations from 75,000 AI answers to non-branded prompts in five industries, on ChatGPT, Google AI Mode and Perplexity. Listicles made up 21.9%, articles 16.7% and product pages 13.7%, the three largest; how-to guides made up 6.2% and comparison pages 2.2% ([Peec AI's Tom Wells](https://www.wix.com/studio/ai-search-lab/research/content-types-most-cited-by-llms), on Wix's AI Search Lab, March 2026).

Profound's April table and Peec's table have no row for definitive guides or original research, so this skill quotes no share for them. These numbers show what was cited at the time, not that a format causes citations.

**Weak spots to fix:**
- Generic blog posts without structure
- Thin product pages with marketing fluff
- Gated content (behind a login or a form)
- Content without dates or author attribution
- PDF-only content (publish the text as a web page too; Microsoft says PDFs often lack the headings and metadata that HTML gives, [Microsoft Advertising](https://about.ads.microsoft.com/en/blog/post/october-2025/optimizing-your-content-for-inclusion-in-ai-search-answers), 8 October 2025)

---

## Monitoring AI Visibility

### Start with the free reports

Google and Bing count how often your site appears in their AI answers, for free: Search Console's generative AI report counts impressions in AI Overviews and AI Mode, and Bing Webmaster Tools' AI Performance report counts citations in Copilot and Bing's AI summaries ([Bing](https://blogs.bing.com/webmaster/February-2026/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview)). These are answers real people saw. `search-console-insights` reads both (`references/ai-reports.md`). We found no such free report from OpenAI, Perplexity or Anthropic; for those, ask the engines yourself (below).

### What to Track

| Metric | What It Measures | How to Check |
|--------|-----------------|-------------|
| AI Overview presence | Do AI Overviews appear for your queries? | Manual check or Semrush/Ahrefs; Search Console's generative AI report gives your site's impressions in AI Overviews and AI Mode, not which queries showed one |
| Brand citation rate | How often you're cited in AI answers | AI visibility tools (see below) |
| Share of AI voice | Your citations vs. competitors | Peec AI, Otterly, ZipTie |
| Citation sentiment | How AI describes your brand | Manual review + monitoring tools |
| Source attribution | Which of your pages get cited | Bing's AI Performance report (Copilot); referral traffic from AI sources |

### AI Visibility Monitoring Tools

This is a starting list, not a recommendation or a test: each tool's page names the engines it tracks, and those lists change, so read the page for the engine you need. Google says "No third-party tool has access to our internal ranking or AI systems" ([Google](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide)), so weigh a tool's advice against Google's own guidance.

| Tool | Its page |
|------|----------|
| **Otterly AI** | [otterly.ai](https://otterly.ai) |
| **Peec AI** | [peec.ai](https://peec.ai) |
| **ZipTie** | [ziptie.dev](https://ziptie.dev) |
| **LLMrefs** | [llmrefs.com](https://llmrefs.com) |

### DIY Monitoring (No Tools)

AI answers change from one run to the next, so one ask proves little. A 2026 study argues that
visibility in AI search should be measured as a spread over repeated runs, not one result
([Schulte, Bleeker & Kaufmann](https://arxiv.org/abs/2604.07585)).

How often:
- **Weekly** if you are actively working on your AI visibility.
- **Every 2 or 4 weeks** otherwise.

Judge a trend over several runs, never from one.

Each time:
1. Pick your top 20 questions, asked the way a customer would, without your business name
2. Ask each one in ChatGPT, Perplexity and Google several times (3 is a good start), and note the date
3. Record: in how many answers are you named or cited? Who else is? Which page?
4. Log it in a spreadsheet as "named in N of M answers", so a trend shows over time

Automated alternative: `search-console-insights` has a weekly "does AI name you?" check
(`references/geo-check.md`) that asks each of your buyer questions 3 times per run in the chat
engines (Google's AI Mode and AI Overview get one answer each),
counts mentions and citations in code, and trends them next to your Google rankings.
It runs weekly, also for an owner who would check by hand only every 2 or 4 weeks: through
OpenRouter a week's run cost about 0.72 US dollars per site (the Costs section of that `geo-check.md`, measured 2026-09-26; prices change).

---

## AI SEO for Different Content Types

### SaaS Product Pages

**Goal:** Get cited in "What is [category]?" and "Best [category]" queries.

**Optimize:**
- Near the top, say in sentences what the product does, who it is for, what problem it solves, and when it is the right choice and when it is not. The tables and figures below add to that; they don't replace it (`website-new-page`'s content review asks the same of a product or service page)
- Feature comparison tables (you vs. category, not just competitors)
- Specific metrics ("processes 10,000 transactions/sec" not "blazing fast")
- Customer count or social proof with numbers
- Pricing transparency (show your pricing as text on the page, and add a `/pricing.md` file so software that reads your site can parse your plans without rendering your page; see "Machine-Readable Files" above)
- FAQ section addressing common buyer questions

### Blog Content

**Goal:** Get cited as an authoritative source on topics in your space.

**Optimize:**
- One clear target query per post (match heading to query)
- Definition in first paragraph for "What is" queries
- Original data, research, or expert quotes
- "Last updated" date visible
- Author bio with relevant credentials
- Internal links to related product/feature pages

### Comparison/Alternative Pages

**Goal:** Get cited in "[X] vs [Y]" and "Best [X] alternatives" queries.

**Optimize:**
- Structured comparison tables (not just prose)
- Fair and balanced (say where a competitor is the better choice)
- Specific criteria with ratings or scores
- Updated pricing and feature data
- Use `website-new-page` to build these pages

### Documentation / Help Content

**Goal:** Get cited in "How to [X] with [your product]" queries.

**Optimize:**
- Step-by-step format with numbered lists
- Code examples where relevant
- HowTo schema markup (describes the steps to machines; Google has shown no HowTo rich results since September 2023)
- Screenshots with descriptive alt text
- Clear prerequisites and expected outcomes

---

## Common Mistakes

- **Ignoring AI search entirely** — AI Overviews showed on about 45% of the queries BrightEdge tracked in late 2025
- **Tuning a page no engine finds** — The GEO gains were measured on pages the engine already had, and in a 2026 study (a preprint) FAQ blocks and schema went with more citations only across websites, not within one, and with slightly fewer at equal search rank; another 2026 study did find more within one for pages with Article or FAQ schema. Start with a page whose title and a paragraph answer the question (see [What the 2026 studies found](#what-the-2026-studies-found))
- **Treating AI SEO as separate from SEO** — Good traditional SEO is the foundation; AI SEO adds structure and authority on top
- **Writing for AI, not humans** — Write for the reader first: content that reads like it was written to game an algorithm is hard to trust
- **No freshness signals** — Show when content was last updated, and update it (see the freshness note in Pillar 2)
- **Gating all content** — Keep your most authoritative content open, outside any login or form
- **Ignoring third-party presence** — Run your key queries (Step 1 of the audit), note which sites the answers cite, and be present on the ones you can reach instead of relying on your own blog alone
- **No structured data** — Schema markup describes your content to machines; Google says no special schema is needed to appear in AI Overviews, so treat it as good hygiene
- **Keyword stuffing** — It lowered visibility by about 8% on the Princeton GEO study's main measure, the only method that did
- **Hiding pricing behind "contact sales"** — Software reading your site for a buyer can only use what it can read. Add a `/pricing.md` file
- **Blocking the search bots** — OpenAI says a site that blocks OAI-SearchBot is not shown in ChatGPT's search answers, though it can still appear as a link; Anthropic says blocking Claude-SearchBot may reduce your visibility in Claude's search; Perplexity recommends allowing PerplexityBot so your site appears. Blocking the training bots (GPTBot, ClaudeBot) is a separate choice; on Cloudflare, make it with Disallow for Training, not Block, which also keeps Googlebot, Bingbot and Applebot out (Step 4)
- **Generic content without data** — "We're the best" gives a reader nothing to check. A specific claim with a source does (for example "Our customers see 3x improvement in [metric]", if you can show it)
- **Forgetting to monitor** — You can't improve what you don't measure. Check AI visibility monthly at minimum

---

## Tool Integrations

For implementation, see the tools registry in the marketing-skills repo (`Devel/marketingskills/tools/REGISTRY.md`), if available on this machine.

| Tool | Use For |
|------|---------|
| `semrush` | AI Overview tracking, keyword research, content gap analysis |
| `ahrefs` | Backlink analysis, content explorer, AI Overview data |
| `gsc` | Search Console performance data, query tracking |
| `ga4` | Referral traffic from AI sources |

---

## Task-Specific Questions

1. What are your top 10-20 most important queries?
2. Have you checked if AI answers exist for those queries today?
3. Do you have structured data (schema markup) on your site?
4. What content types do you publish? (Blog, docs, comparisons, etc.)
5. Are competitors being cited by AI where you're not?
6. Do you have a Wikipedia page or presence on review sites?

---

## Related Skills

- **seo-audit**: For traditional technical and on-page SEO audits
- **schema-markup**: For implementing structured data
- **website-new-page**: For writing a new page, a comparison page included
- **copywriting**: For writing content that's both human-readable and AI-extractable
