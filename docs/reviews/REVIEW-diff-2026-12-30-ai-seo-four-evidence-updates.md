# DIFF review: four evidence updates for `ai-seo` (2026-12-30)

Base `8d63b785` (origin/main). Normal depth, Codex alone (REVIEW-RULES) plus the host's fresh-eyes
pass at round 1 (a Sonnet subagent that did not write the change), logged. The change edits
`SKILL.md` files that agents load, so it is never Light. The script's warning that the standard
pair was not met applies. Gate `20261230T083844Z-21496`. Quotes from each cited page, read on
2026-12-29, went to every seat as evidence.

| Round | Head | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|---|
| 1 | `6dfe5287` | Codex | 1 / 1 / 0 | a stale "no study" in the platform file; one study given another dataset's countries |
| 1 | `6dfe5287` | fresh-eyes | 2 / 0 / 2 | the same two, and two wordings |
| 2 | `de0eb79f` | Codex | 1 / 0 / 0 | round 1's fixes confirmed, except a second "no test" sentence in the platform file |
| wording pass | `f406e98c` | Codex | 0 / 0 / 0 | clean, on F2-01's fix; this record was not sent |

Tokens and time: Codex 44,550 (73 s) and 30,376 (60 s), wording pass 29,266 (40 s).
Fresh-eyes 122,728 (47 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex, fresh-eyes | `platform-ranking-factors.md` said no study measures what schema does to AI visibility; the change cites one | fixed: the bullet gives the Ahrefs and SISTRIX results; confirmed in round 2 |
| F1-02 | BUG | fresh-eyes (Codex: RISK) | The countries given for BrightLocal's study come from a separate BrightLocal dataset | fixed: the text says the study page names none and where the separate check ran; confirmed in round 2 |
| F1-03 | NIT | fresh-eyes | "comparison pages" can be read as "X vs Y" pages | fixed: "left unchanged as a control"; confirmed in round 2 |
| F1-04 | NIT | fresh-eyes | "did find more within one" also covered FAQ blocks, which SISTRIX's figure does not | fixed: names Article or FAQ schema; confirmed in round 2 |
| F2-01 | BUG | Codex | "We found no Google-specific test … apart from Ahrefs" is contradicted by the Otterly test the skill cites | fixed: sentence removed; confirmed by the wording pass |

F2-01's fix removes a sentence about the evidence and changes nothing an agent does, so it owes no
further round (step 6).

UNVERIFIABLE entries: the publication dates and BrightLocal's three platforms were answered from the
pages in round 2's evidence. That BrightLocal's study page names no country: its article text was
searched for countries, regions and cities, and none was found. The two "we found no" sentences
(English pages for small local businesses; a German-language local figure) report web searches made on
2026-12-29 and claim no more. Chen & Koudas was read in full for its own gate on 2026-11-10.

## Tests

- Claims sweep before round 1: 18 sentences, each checked against the page or file it describes.
- `make check` on the final text: exit 0.
