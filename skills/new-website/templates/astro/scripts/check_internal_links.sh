#!/usr/bin/env bash
# Warn-only INTERNAL-link audit. Builds the inbound-link graph of the site and prints
# which pages are ORPHANED (no internal link points at them — invisible to crawlers and
# browsing humans) or THIN (a single inbound link, usually just the nav/footer, no
# contextual in-body link). It never fails on link FINDINGS (orphan/thin pages → exit 0); it
# exits non-zero when it cannot audit: no git repository, two different site: hosts, a broken
# auto-build, a failed mktemp, a missing scripts/orphan-exempt.mjs or node, or a bad line in
# orphan-exempt.txt.
# It's the judgment-side sweep, the script form of the `internal-link-audit` skill.
#
# The HARD gate is tests/orphans.spec.ts (offline, in CI): it fails if any page is
# unreachable from the home page. This script is the richer report you act on — it tells
# you the inbound COUNT per page (orphans AND thin pages), which the pass/fail gate can't.
#
# Usage: bash scripts/check_internal_links.sh   (builds if dist/ is missing)
# Portable to macOS bash 3.2 (no mapfile / no set -u).
# Outside a git repository `cd ""` would carry on wherever it was started (bash 3.2) or fail (bash 5).
TOP="$(git rev-parse --show-toplevel)" && cd "$TOP" \
  || { echo "✗ not inside a git repository — cannot find the site. Run this from the site's folder (git init it first)." >&2; exit 1; }

# orphan-exempt.txt is read by node, through the module the spec uses too. Check both first, before
# any build: an existing dist/ is never rebuilt, so nothing else would show that node is missing.
if [ ! -f scripts/orphan-exempt.mjs ]; then
  echo "✗ scripts/orphan-exempt.mjs is missing. Take scripts/check_internal_links.sh, scripts/orphan-exempt.mjs and tests/orphans.spec.ts together." >&2
  exit 1
fi
if ! command -v node >/dev/null; then
  echo "✗ node is not on PATH. check_internal_links.sh now needs node to read orphan-exempt.txt." >&2
  exit 1
fi

# Audit the SHIPPED build. If dist/ is missing, build it and fail LOUDLY on a broken
# build — never print an authoritative graph from a missing/partial dist/. If dist/
# already exists, say we're reusing it (it may be stale; rebuild for a fresh audit).
if [ -d dist ]; then
  echo "ℹ using existing dist/ (not rebuilding — run 'npm run build' first for a fresh audit)" >&2
else
  echo "→ dist/ missing — building…" >&2
  if ! npm run build; then
    echo "✗ build failed — cannot audit links against a missing/partial dist/. Fix the build, then re-run." >&2
    exit 1
  fi
fi

# Own production host, derived from `site:` in astro.config.mjs so this stays
# domain-agnostic. An absolute link to this host counts as internal, same as the tests.
# The key must start its name (`website:` is another key), read as bytes, as in scripts/ship.sh.
# A line that starts with // is skipped; an old address in a trailing or /* */ comment is read.
SITE_HOST=$(export LC_ALL=C; hi=$'\200-\377'; ws=$'\302\240|\357\273\277|\341\232\200|\342\200[\200-\212\250\251\257]|\342\201\237|\343\200\200'; sed -E '/^[[:space:]]*\/\//d' astro.config.mjs 2>/dev/null \
  | grep -oE "(^|[^[:alnum:]_\$.$hi-]|$ws)site:[[:space:]]*['\"]https?://[^'\"]+" \
  | tr 'A-Z' 'a-z' | sed -E "s#.*://(www\.)?##; s#/.*##" | sort -u)
if [ "$(printf '%s' "$SITE_HOST" | grep -c .)" -gt 1 ]; then
  echo "✗ astro.config.mjs holds more than one site: address ($(printf '%s' "$SITE_HOST" | tr '\n' ' ')) — cannot tell which is this site's. Delete the other." >&2
  exit 1
fi
[ -n "$SITE_HOST" ] || SITE_HOST="__no_site_configured__"

# dist/<name>.html  ->  /<name>   (build.format:'file');  dist/index.html -> /
file_to_path() {
  local f="${1#dist}"; f="${f%.html}"
  case "$f" in
    /index|"") echo "/" ;;
    */index)   echo "${f%/index}" ;;   # tolerate format:'directory' too
    *)         echo "$f" ;;
  esac
}

# href -> in-site page path, or non-zero for an external / non-page link. Drops the
# query + fragment (a link to /x?a#b still reaches page /x) and the trailing slash.
#
# Resolves ROOT-RELATIVE (/about) and ABSOLUTE-on-host (https://site/about) links — the
# kit's link convention. It does NOT resolve PAGE-RELATIVE hrefs (about, ./team,
# ../pricing): those are dropped, so a page reachable ONLY via a page-relative link is
# over-reported here as ORPHAN/THIN. The hard gate `tests/orphans.spec.ts` DOES resolve
# them (via `new URL`) and is authoritative; this advisory script intentionally stays
# simple. Prefer root-relative links (the convention) and this divergence never bites.
normalize() {
  local h="$1" rest host
  case "$h" in
    //*) return 1 ;;                                   # protocol-relative = external
    http://*|https://*)
      rest="${h#*://}"; host=$(printf '%s' "${rest%%/*}" | tr 'A-Z' 'a-z'); host="${host#www.}"
      [ "$host" = "$SITE_HOST" ] || return 1   # case-insensitive, matching orphans.spec.ts
      case "$rest" in */*) h="/${rest#*/}" ;; *) h="/" ;; esac ;;
    /*) : ;;                                           # root-relative
    *)  return 1 ;;                                    # mailto:/tel:/#frag/PAGE-relative (see header)
  esac
  h="${h%%[?#]*}"; h="${h%/}"; [ -z "$h" ] && h="/"
  echo "$h"
}

# A failed mktemp must stop the run: with no file the audit would print "0 pages" and exit 0.
LINKS=""; PAGESF=""
trap 'rm -f "$LINKS" "$PAGESF"' EXIT
LINKS=$(mktemp) || { echo "✗ mktemp failed — cannot audit links without a temporary file." >&2; exit 1; }
PAGESF=$(mktemp) || { echo "✗ mktemp failed — cannot audit links without a temporary file." >&2; exit 1; }

# An <a>'s href in any quoting; raw HTML in a page is not rewritten to double quotes. `data-href` is not one.
# Attributes before it are taken whole, so `href=` written inside another one's value is not a link.
HREF="href=(\"[^\"]+\"|'[^']+'|[^[:space:]>\"']+)"
ATTR="[^[:space:]>/=]+([[:space:]]*=[[:space:]]*(\"[^\"]*\"|'[^']*')[[:space:]/]*|[[:space:]]*=[[:space:]]*[^[:space:]\"'>][^[:space:]>]*[[:space:]]+|[[:space:]/]+)"

# One pass over the built HTML: record every page, and every "target<TAB>source" edge.
for f in $(find dist -name '*.html' 2>/dev/null); do
  src=$(file_to_path "$f")
  echo "$src" >> "$PAGESF"
  grep -oE "<a[[:space:]/]+($ATTR)*$HREF" "$f" 2>/dev/null \
    | grep -oE "$HREF\$" | sed -E "s/^href=//; s/^[\"']//; s/[\"']\$//; s/&#x26;/\&/g; s/&amp;/\&/g" \
    | while IFS= read -r href; do
        tgt=$(normalize "$href") && printf '%s\t%s\n' "$tgt" "$src"
      done >> "$LINKS"
done

NPAGES=$(sort -u "$PAGESF" | grep -c .)
NLINKS=$(grep -c . "$LINKS")

# Distinct (target,source) inbound count per page, ignoring self-links.
INBOUND=$(awk -F'\t' '$1!=$2 && !seen[$1 SUBSEP $2]++ { cnt[$1]++ }
                      END { for (t in cnt) print cnt[t] "\t" t }' "$LINKS")

# Pages never reported as orphans: the 404 page (reached by a wrong address, not a link) and the
# ones orphan-exempt.txt lists, the site's own list of pages left unlinked on purpose. A bad file
# stops the run; the module's message names the file and line.
if ! listed="$(node scripts/orphan-exempt.mjs "$PWD")"; then
  exit 1
fi
EXEMPT="/404
$listed"
# A spec still in the old form keeps its own list, which nothing reads now: say so, go on.
if [ -f tests/orphans.spec.ts ] && grep -q ORPHAN_EXEMPT tests/orphans.spec.ts; then
  echo "⚠ tests/orphans.spec.ts still holds ORPHAN_EXEMPT: the list now lives in orphan-exempt.txt, and entries still in the spec are not read." >&2
fi

# Orphans = pages that received zero inbound edges (and aren't the home root).
orphans=""; thin=""; nok=0
while IFS= read -r p; do
  [ -n "$p" ] || continue
  [ "$p" = "/" ] && continue
  c=$(echo "$INBOUND" | awk -F'\t' -v t="$p" '$2==t{print $1}')
  if [ -z "$c" ]; then
    case "
$EXEMPT
" in
      *"
$p
"*) ;;
      *) orphans="$orphans$p
" ;;
    esac
  elif [ "$c" = "1" ]; then
    one=$(awk -F'\t' -v t="$p" '$1==t && $1!=$2 {print $2; exit}' "$LINKS")
    thin="$thin$p  <-  $one
"
  else
    nok=$((nok+1))
  fi
done < <(sort -u "$PAGESF")

norphan=$(printf '%s' "$orphans" | grep -c .)
nthin=$(printf '%s' "$thin" | grep -c .)

# Click depth from the home page (BFS over source→target edges via fixed-point
# relaxation — fine for a marketing site's handful of pages). The internal-linking
# strategy (see the internal-link-audit / site-architecture skills) wants important
# pages within ~3 clicks of home: a deeper page bleeds crawl priority and PageRank.
DEEP=$(awk -F'\t' '
  # Discriminate by tab, not FNR==NR: an empty LINKS file would make the FNR==NR idiom
  # misread the first PAGES line as an edge. Edge lines have a tab; PAGES paths never do.
  /\t/    { e_src[++ne]=$2; e_tgt[ne]=$1; next }        # LINKS: source($2) -> target($1)
  { pages[$0]=1 }                                       # PAGES line (no tab)
  END {
    for (p in pages) depth[p] = -1
    depth["/"] = 0
    changed = 1
    while (changed) {
      changed = 0
      for (i=1;i<=ne;i++) {
        s=e_src[i]; t=e_tgt[i]
        if (depth[s] >= 0 && (t in pages) && (depth[t] < 0 || depth[t] > depth[s]+1)) {
          depth[t] = depth[s] + 1; changed = 1
        }
      }
    }
    for (p in pages) if (depth[p] > 3) print depth[p] "\t" p   # >3 clicks from home
  }
' "$LINKS" "$PAGESF" | sort -rn)
ndeep=$(printf '%s' "$DEEP" | grep -c .)

printf '# Internal link audit — %d pages, %d internal links\n' "$NPAGES" "$NLINKS"

printf '\n## ORPHANS — in the build but NO internal link points here (%d)\n' "$norphan"
if [ "$norphan" -gt 0 ]; then
  printf '%s' "$orphans"
  printf '%s\n' '→ Add a contextual in-body link from a related page, or a nav/footer entry in'
  printf '%s\n' '  src/config.ts. Sibling pages (e.g. all the X-vs-Y comparisons) should cross-link;'
  printf '%s\n' '  a footer group that lists only ONE of a set leaves the rest orphaned.'
else
  printf '(none — every page is linked)\n'
fi

printf '\n## THIN — exactly one inbound link, usually just the nav/footer (%d)\n' "$nthin"
if [ "$nthin" -gt 0 ]; then
  printf '%s' "$thin"
  printf '%s\n' '→ Not broken, but weakly connected: one contextual in-body link from a topically'
  printf '%s\n' '  related page strengthens crawl depth and internal PageRank.'
else
  printf '(none)\n'
fi

printf '\n## OK: %d page(s) with ≥2 inbound links (home, orphan and thin pages excluded)\n' "$nok"

# Click-depth is an ORTHOGONAL axis (a page can be both thin AND deep), so it's
# reported separately rather than folded into the inbound-count partition above.
printf '\n## DEEP — more than 3 clicks from the home page (%d)\n' "$ndeep"
if [ "$ndeep" -gt 0 ]; then
  printf '%s\n' "$DEEP" | while IFS="$(printf '\t')" read -r d p; do printf '%s clicks  %s\n' "$d" "$p"; done
  printf '%s\n' '→ Add a link from a shallower hub/section page so important content sits within'
  printf '%s\n' '  ~3 clicks of home (crawl depth — see site-architecture internal-linking strategy).'
else
  printf '(none — every reachable page is within 3 clicks of home)\n'
fi

printf '\n_Warn-only: this check never fails the build. Hard gate is tests/orphans.spec.ts._\n'

exit 0
