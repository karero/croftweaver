# DIFF review: directory pointer links to the install steps (2026-12-23)

Gate `20261223T091951Z-78897`, normal depth, Codex plus fresh-eyes in round 1, Codex alone after.

| Round | Seat | Tokens | Findings | Outcome |
|---|---|---|---|---|
| 1 | Codex | 27,516 | BUG manifest description still promised install commands; BUG Cloudflare given as required; RISK guard missed list items and inline code | all fixed |
| 1 | fresh-eyes (Sonnet) | 112,020 | BUG stale README line on pointer/; RISK guard missed `/plugin install`, prose `npm create`, `sudo npm i`, `gh repo clone`; RISK manifest not scanned; RISK no-fetch sentence untested; RISK troubleshooting said "Install Croftweaver"; NIT no support link | all fixed |
| 2 | Codex (verify) | 17,345 | 8 of 9 confirmed; RISK guard missed `sudo curl … \| sh` and prose `pnpm create` | fixed |
| 3 | Codex (verify) | 22,187 | both confirmed; RISK `sudo` inside inline code slipped past | re-sorted: rare (an edit would have to put a sudo downloader in inline code); fixed anyway in one line, checked by hand and by a regression case, not re-reviewed |

Not checked by any seat: whether the directory's policy check accepts a link-only pointer. The next release's scratch-branch Validate and the directory's own check will show it.
