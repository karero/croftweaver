#!/usr/bin/env bash
# Warn-only outgoing-link liveness check. Fetches every external link in the built
# site and prints a grouped report. It NEVER fails the build over what it finds (exits 0) — link
# rot depends on third-party uptime and bot policies, which must not gate a deploy. It exits 1 when
# it cannot audit: no git repository, two different site: hosts, no built page, a failed mktemp, or a
# missing scripts/page-links.mjs, node or node-html-parser.
# The hard gate is tests/links.spec.ts (offline, blocks known-dead domains). This is
# the network-dependent complement, the script form of the `outgoing-link-audit`
# skill, used for the pre-launch warning and the monthly scheduled run.
#
# Usage: bash scripts/check_external_links.sh [--count]   (builds if dist/ is missing)
# --count prints the number of distinct external links and fetches nothing.
# Portable to macOS bash 3.2 (no mapfile / no set -u).
# Outside a git repository `cd ""` would carry on wherever it was started (bash 3.2) or fail (bash 5).
TOP="$(git rev-parse --show-toplevel)" && cd "$TOP" \
  || { echo "✗ not inside a git repository — cannot find the site. Run this from the site's folder (git init it first)." >&2; exit 1; }

# The pages' links are read by node. Check before any build: an existing dist/ is never rebuilt.
if [ ! -f scripts/page-links.mjs ]; then
  echo "✗ scripts/page-links.mjs is missing. Take scripts/check_internal_links.sh, scripts/check_external_links.sh and scripts/page-links.mjs together." >&2
  exit 1
fi
if ! command -v node >/dev/null; then
  echo "✗ node is not on PATH. check_external_links.sh needs node to read the links." >&2
  exit 1
fi

if [ ! -d dist ] && ! npm run build >/dev/null 2>&1; then
  echo "✗ build failed — cannot audit links against a missing/partial dist/. Fix the build (npm run build), then re-run." >&2
  exit 1
fi
if [ -z "$(find dist -name '*.html' 2>/dev/null)" ]; then
  echo "✗ dist/ holds no HTML page — nothing to audit. Run npm run build, then re-run." >&2
  exit 1
fi

# Own production host, derived from `site:` in astro.config.mjs so this stays
# domain-agnostic across sites, in lower case. Falls back to matching nothing if unset.
# The key must start its name (`website:` is another key), read as bytes, as in scripts/ship.sh.
# A line that starts with // is skipped; an old address in a trailing or /* */ comment is read.
SITE_HOST=$(export LC_ALL=C; hi=$'\200-\377'; ws=$'\302\240|\357\273\277|\341\232\200|\342\200[\200-\212\250\251\257]|\342\201\237|\343\200\200'; sed -E '/^[[:space:]]*\/\//d' astro.config.mjs 2>/dev/null \
  | grep -oE "(^|[^[:alnum:]_\$.$hi-]|$ws)site:[[:space:]]*['\"]https?://[^'\"]+" \
  | tr 'A-Z' 'a-z' | sed -E "s#.*://(www\.)?##; s#^(\[[^]]*\]|[^/:]*).*#\1#" | sort -u)
if [ "$(printf '%s' "$SITE_HOST" | grep -c .)" -gt 1 ]; then
  echo "✗ astro.config.mjs holds more than one site: address ($(printf '%s' "$SITE_HOST" | tr '\n' ' ')) — cannot tell which is this site's. Delete the other." >&2
  exit 1
fi
[ -n "$SITE_HOST" ] || SITE_HOST="__no_site_configured__"

UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15"

# Distinct external destinations from ANCHORS only (matches tests/links.spec.ts's
# a[href] scope — excludes <link rel="dns-prefetch"> resource hints, which 404 on the
# bare host but aren't navigable links). Drop our own domain (hosts compared as
# lower-case plain strings, as in check_internal_links.sh).
HREFS=""
trap 'rm -f "$HREFS"' EXIT
HREFS=$(mktemp) || { echo "✗ mktemp failed — cannot audit links without a temporary file." >&2; exit 1; }
find dist -name '*.html' | node scripts/page-links.mjs >"$HREFS" || exit 1
URLS=()
while IFS= read -r line; do URLS+=("$line"); done < <(
  cut -f2- "$HREFS" \
    | grep -E '^https?://.' \
    | SITE_HOST="$SITE_HOST" awk '{ h = $0; sub(/^[^:]*:\/\//, "", h); sub(/[\/?#].*/, "", h); h = tolower(h); sub(/^www\./, "", h); if (h ~ /^\[/) sub(/\].*/, "]", h); else sub(/:.*/, "", h); if (h != ENVIRON["SITE_HOST"]) print }' \
    | sort -u
)
if [ "${1:-}" = --count ]; then echo "${#URLS[@]}"; exit 0; fi

host() { local h="${1#*://}"; h="${h%%/*}"; echo "${h#www.}"; }

dead=(); redirect=(); unverified=(); ok=0
for url in "${URLS[@]}"; do
  out=$(curl -sS -o /dev/null -A "$UA" -L --max-time 25 \
        -w '%{http_code} %{url_effective}' "$url" 2>/dev/null) || out="000 $url"
  code="${out%% *}"; final="${out#* }"
  case "$code" in
    200)
      if [ "$(host "$url")" != "$(host "$final")" ]; then
        redirect+=("$url  ->  $final")
      else
        ok=$((ok + 1))
      fi ;;
    404 | 410 | 5??) dead+=("$code  $url  ->  $final") ;;
    *)               unverified+=("$code  $url") ;;   # 403/429/999/000 = usually bot-block
  esac
done

emit() {  # emit "Title" "${array[@]}"
  local title="$1"; shift
  printf '\n## %s (%d)\n' "$title" "$#"
  if [ "$#" -gt 0 ]; then printf '%s\n' "$@"; else printf '(none)\n'; fi
}

printf '# Outgoing link audit — %d distinct external links\n' "${#URLS[@]}"
emit 'DEAD — 4xx/5xx, fix or remove' ${dead[@]+"${dead[@]}"}
emit 'REDIRECT off-domain — review for rebrand' ${redirect[@]+"${redirect[@]}"}
emit 'UNVERIFIED — likely bot-blocked (403/429/999/timeout), not necessarily dead' ${unverified[@]+"${unverified[@]}"}
printf '\n## OK: %d links healthy (200, same domain)\n' "$ok"
printf '\n_Warn-only: this check never fails the build. Hard gate is tests/links.spec.ts._\n'

exit 0
