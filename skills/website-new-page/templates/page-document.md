# Page document: <working title>

Status: draft | in content review (round N) | approved by the owner on <date>

The brief is one page at most. Fill each field in plain words; delete the hints. The draft at the
end is the approved text: the build is checked against it.

## Brief

**Page type.** An article that answers a question, a home page, a product or service page, or a
contact or legal page. The review judges depth and FAQ by this.

**Reader.** Who reads this, and what do they already know? (One or two sentences.)

**Main query.** What they type into a search box or ask an AI. Then two or three related ones.
<!-- Example, made up: "how to keep a sourdough starter alive"; related: "sourdough starter
smells like nail polish", "revive a neglected starter". -->

**Pages that already aim at this search.** Each page of this site whose title, H1, description or
main query aims at the main query or a related one, or that Search Console shows drawing impressions
for one, with what it shares. Not the page's own versions in other languages, nor the page being
rewritten. Then, for each page, the decision: a new page, and what keeps the two apart; extend that
page instead (this document then rewrites it; one page at most); or a new page that narrows that
page, with its new title, description or sentences written out. "None" is an answer.

**After reading.** What the reader should do next (a link, a form, a download).

**Title, H1, description.** Led by the search words. Keep the site's limits (`website-seo-geo`).

**Original angle.** What this page says that the top results do not, in one sentence. Say which
kind it is: a provocative point, our own experience or process, or an outlook on where this is
going.

**Outline.** One line per section, and what the reader must learn from it.

**Graphics.** Which idea needs a picture, and whether it is a simple diagram or a richer
illustration. "None" is an answer; say why.

**FAQ.** Four to six questions. Each adds something the body does not say.

**Inputs.** Every document, link or note the owner supplied, each marked **source** or **ideas
only**. Ideas-only input may suggest questions to research. It never backs a claim, a citation or
a link unless the owner reclassifies it after the source has been read.

**Links.** The page's hub, or "none" and why. The pages that will link here, with the sentence
each gets (the owner approves these sentences at the go, like the rest). The hub and sibling pages
this page links to. <!-- Hint: include a page that already ranks. The page's own back-link
sentence belongs in the Draft; a breadcrumb component is named in `--skip`. -->

**Claims.** One row per claim a reader could check.

| Claim | Source (a page the reader can open) | Owner sign-off needed? |
|---|---|---|
| | | |

**Outbound links.** Each link is a source, a neutral reference or an endorsement. A commercial
site needs the owner's sign-off.

| Link | Kind | Owner sign-off |
|---|---|---|
| | | |

**What we will not say**, and why. (A line per item: the claim, and the reason.)

**Proof the reader can see.** Every proof point is one the reader can open or understand without
access. No internal ticket, pull request or repository names on a public page.

**Research file.** Path to the saved research (top results, an AI answer, what they cover and
miss). The content review reads it with this document.

**Moved from an old site.** Fill this in only when the page replaces one on another site; else
delete it. (SKILL.md, "Moving a page from an old site".)

- *Old address*, as Search Console lists it, and *new address*.
- *Address decision:* keep it, or the new path (which gets a redirect, and its closing-slash twin).
- *Search Console:* the old site's property, or "none" with the reason the four-week check is
  skipped.
- *Windows* (28 days each, fixed dates): before = <start> to <day before go-live> on the old
  address; after = <day after go-live> to <end> on the new address. Run the check on <date>.
- *Section table:* one row for each section of the saved old page, by its old heading, and one
  for each download, form and embed with its target. The research file's "Old page" section is
  the source.

| Old section, download, form or embed (target) | Kept, rewritten, merged into (which), or dropped | Reason if dropped |
|---|---|---|
| | | |

## Draft

Title: <the final title>
Description: <the final meta description>

# <the final H1>

<The full copy, section by section, exactly as it should appear: headings, paragraphs, lists, the
FAQ under a heading called "FAQ", "Frequently asked questions", "Häufige Fragen" or "Häufig gestellte
Fragen" (each may end in "(FAQ)"), one question per sub-heading.
Links are [words](url). Write text that is part of the page's design (breadcrumbs, a byline, button
labels) in the build, not here, and name those components with --skip when you run the text check.>
