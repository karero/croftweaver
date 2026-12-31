#!/usr/bin/env bash
#
# test_link_reports.sh — runs the starter's scripts/check_external_links.sh the way a site runs
# it (bash from the site's repo), with a stub npm and a stub curl, so it needs no network.
#
# Why it exists: a failed build was swallowed and the report said "0 links healthy", and a URL
# written with &amp; in the HTML went to the server with the entity in it. These cases pin that
# a build the script cannot audit stops it with exit 1 and a message, and that the URL it
# fetches has & where the HTML has &amp;.
#
# The internal-link report is run on built pages too: a page orphan-exempt.txt names is not an
# orphan, an unlisted one still is, and a bad line in the file stops the run. Both reports must
# read a link however it is written, and stop when they cannot read links at all.
#
# The cases that read links need the starter's node-html-parser: `npm ci` in
# skills/new-website/templates/astro, or LINK_PARSER_NODE_MODULES=<a node_modules that holds it>.
# Without it they are skipped, and with REQUIRE_LINK_PARSER=1 (CI) that is a failure.
#
# Usage: bash scripts/test_link_reports.sh
set -u
# A git hook, or git rebase --exec in a linked worktree, sets GIT_DIR: clear git's own variables,
# or the git calls below act on the caller's repository.
unset $(git rev-parse --local-env-vars 2>/dev/null)
command -v git >/dev/null 2>&1 || { echo "FAIL test_link_reports.sh needs git"; exit 1; }
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT="$(dirname -- "$HERE")"
ASTRO="$ROOT/skills/new-website/templates/astro"
LS="$ASTRO/scripts/check_external_links.sh"
IL="$ASTRO/scripts/check_internal_links.sh"
NM="${LINK_PARSER_NODE_MODULES:-$ASTRO/node_modules}"
[ -f "$NM/node-html-parser/package.json" ] || NM=""
T="$(mktemp -d "${TMPDIR:-/tmp}/link-reports-test.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
trap 'rm -rf "$T"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
fails=0
ok()   { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails+1)); }

# npm fails (a build that cannot finish); curl records the URL it was given and answers 200.
mkdir "$T/stub" \
  && printf '#!/bin/sh\necho "npm: stub: build failed" >&2\nexit 1\n' >"$T/stub/npm" \
  && printf '#!/bin/sh\nfor a in "$@"; do u="$a"; done\necho "$u" >>"$CURL_LOG"\nprintf "200 %%s" "$u"\n' >"$T/stub/curl" \
  && chmod +x "$T/stub/npm" "$T/stub/curl" \
  || { echo "FAIL — could not build the stubs."; exit 1; }

# site <name> — a fresh site repo with the starter's link reader, and its parser if there is one;
# its path is in $S.
site() {
  S="$T/$1"
  mkdir "$S" "$S/scripts" && git init -q "$S" \
    && cp "$ASTRO/scripts/page-links.mjs" "$ASTRO/scripts/orphan-exempt.mjs" "$S/scripts/" \
    && printf "export default { site: 'https://example.com' };\n" >"$S/astro.config.mjs" \
    && { [ -z "$NM" ] || ln -s "$NM" "$S/node_modules"; } \
    || { echo "FAIL — could not build the $1 fixture."; exit 1; }
}
# run — runs the script from $S; sets rc, out (stdout and stderr), urls (what curl was asked for).
run() {
  : >"$T/curl.log"
  out="$(cd "$S" && CURL_LOG="$T/curl.log" PATH="$T/stub:$PATH" bash "$LS" 2>&1 </dev/null)"; rc=$?
  urls="$(cat "$T/curl.log")"
}

# No dist/ and a build that fails: exit 1, a message, no report.
site nodist
run
if [ "$rc" -eq 1 ] && [ -z "$urls" ] && printf '%s' "$out" | grep -q 'build failed' \
   && ! printf '%s' "$out" | grep -q 'links healthy'; then
  ok "no dist/ and a failing build: exit 1, says so, prints no report"
else
  fail "no dist/ and a failing build: exit $rc, out: $out"
fi

# A dist/ with no page in it: exit 1, a message, no report.
site emptydist
mkdir "$S/dist"
run
if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'holds no HTML page' \
   && ! printf '%s' "$out" | grep -q 'links healthy'; then
  ok "a dist/ with no page: exit 1, says so, prints no report"
else
  fail "a dist/ with no page: exit $rc, out: $out"
fi

# --- what the reports must not pass without checking -----------------------------------------
# stops <label> <message> — runs both reports from $S; each must exit 1, say <message> and report nothing.
stops() {
  local label="$1" want="$2" sc o r
  for sc in "$LS" "$IL"; do
    o="$(cd "$S" && CURL_LOG="$T/curl.log" PATH="$T/stub:$PATH" GIT_CEILING_DIRECTORIES="$T" bash "$sc" 2>&1 </dev/null)"; r=$?
    if [ "$r" -eq 1 ] && printf '%s' "$o" | grep -qF "$want" && ! printf '%s' "$o" | grep -q '^# '; then
      ok "${sc##*/}: $label: exit 1, says so, prints no report"
    else
      fail "${sc##*/}: $label: exit $r, out: $o"
    fi
  done
}

# Outside a git repository: the old `cd "$(git rev-parse …)" || exit 0` passed or ran wherever it was.
site nogit
rm -rf "$S/.git"
mkdir "$S/dist"
printf '<a href="https://a.invalid/p">a</a>\n' >"$S/dist/index.html"
stops "no git repository" 'not inside a git repository'

# Two different hosts that are not on comment lines: which one is the site's cannot be told.
site twohosts
printf "/*\nsite: 'https://old.example',\n*/\nexport default { site: 'https://example.com' };\n" >"$S/astro.config.mjs"
mkdir "$S/dist"
printf '<a href="https://example.com/about">a</a>\n' >"$S/dist/index.html"
stops "two different site: hosts" 'more than one site: address'
# The link reader is missing (a site that took only one script): both stop and name it.
site noreader
rm "$S/scripts/page-links.mjs"
mkdir "$S/dist" && printf '<a href="https://a.invalid/p">a</a>\n' >"$S/dist/index.html"
stops "no scripts/page-links.mjs" 'scripts/page-links.mjs is missing'

# The parser is missing: stop, never a count of 0 or an audit with no links.
site noparser
rm -f "$S/node_modules"
mkdir "$S/dist" && printf '<a href="https://a.invalid/p">a</a>\n' >"$S/dist/index.html"
stops "node-html-parser is not installed" 'node-html-parser cannot be loaded'
out="$(cd "$S" && PATH="$T/stub:$PATH" bash "$LS" --count 2>/dev/null </dev/null)"; rc=$?
if [ "$rc" -eq 1 ] && [ -z "$out" ]; then ok "--count without the parser: exit 1, prints no number"; else fail "--count without the parser: exit $rc, out: $out"; fi

# No node on PATH (an existing dist/ never builds, so nothing else would notice): both stop and say so.
# Each script runs by its absolute bash, with a PATH holding git and nothing else.
site nonode
mkdir "$S/dist" && printf '<a href="https://a.invalid/p">a</a>\n' >"$S/dist/index.html"
mkdir "$T/gitonly" && ln -s "$(command -v git)" "$T/gitonly/git"
for sc in "$LS" "$IL"; do
  out="$(cd "$S" && PATH="$T/gitonly" /bin/bash "$sc" 2>&1 </dev/null)"; rc=$?
  if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -qF 'node is not on PATH' && ! printf '%s' "$out" | grep -q '^# '; then
    ok "${sc##*/}: no node on PATH stops with a message, before any report"
  else
    fail "${sc##*/}: no node: exit $rc, out: $out"
  fi
done

# new-website's count step, run further down. Its line is looked for here, so a run that skips still checks it.
step="$(grep -x 'bash scripts/check_external_links.sh --count' "$ROOT/skills/new-website/SKILL.md")"
[ -n "$step" ] || fail "new-website/SKILL.md has no line: bash scripts/check_external_links.sh --count"

if [ -z "$NM" ]; then
  echo "skip: the cases that read links, no node-html-parser (see this file's header)."
  [ "${REQUIRE_LINK_PARSER:-}" != 1 ] || fail "REQUIRE_LINK_PARSER=1 and no node-html-parser in $ASTRO/node_modules or LINK_PARSER_NODE_MODULES"
  if [ "$fails" -ne 0 ]; then echo "$fails check(s) FAILED"; exit 1; fi
  echo "all checks passed, but the link-reading cases were skipped"
  exit 0
fi

# Pages as Astro built them, unedited; the expected lists were written from the HTML by hand.
site capture
cap="$HERE/tests/fixtures/link-reports"
# links_of <file> — the addresses page-links.mjs reads from it, one a line.
links_of() { (cd "$S" && printf '%s\n' "$1" | node scripts/page-links.mjs 2>&1 | cut -f2); }
want='/privacy
https://a.invalid/md?x=1&y=2
https://b.invalid/auto
/single
/unquoted
/capital
/data-href
/in-value
/multi-line
https://c.invalid/p?q=1&r=2#frag
/in-pre
/unclosed
/li-one
/li-two
/in-table
https://d.invalid/svg
https://e.invalid/xlink
/noscript
/in-template
/in-details'
got="$(links_of "$cap/astro-7.5.5-markdown-forms.html")"
[ "$got" = "$want" ] && ok "a built Markdown page: every link, and nothing that only looks like one" \
  || fail "a built Markdown page: read [$got]"
want='#main
/astro-single
https://f.invalid/expr?a=1&b=2
/set-html-single
/set-html-caps
/privacy
/legal-notice'
got="$(links_of "$cap/astro-7.5.5-set-html.html")"
[ "$got" = "$want" ] && ok "a built page: set:html links are read, a commented-out link is not" \
  || fail "a built page with set:html: read [$got]"

# A self-closed <style/> or <script/> in inline SVG hides no link and changes no address; an address
# loses what a browser strips.
site svg
mkdir "$S/dist" && printf '<svg><style/></svg><a href="\013HTTPS://a.invalid/ctl\037">a</a>\n<svg><script /></svg><a href="https://a.invalid/after">b</a>\n<a href=" https://a.invalid/ed&#10;ge ">c</a>\n<svg><style data-label=">"/><a href="https://a.invalid/label">d</a></svg>\n<svg><STYLE\n media="all"\n /><a href="https://a.invalid/multi">e</a></svg><style>a::after{content:"<a href=https://no.invalid/css>"}</style>\n<a href="https://a.invalid/q?s=<script/>">f</a>\n' >"$S/dist/index.html"
run
if [ "$rc" -eq 0 ] && [ "$urls" = "$(printf 'https://a.invalid/after\nhttps://a.invalid/ctl\nhttps://a.invalid/edge\nhttps://a.invalid/label\nhttps://a.invalid/multi\nhttps://a.invalid/q?s=<script/>')" ]; then
  ok "a self-closed style or script in SVG, control characters and line breaks in an address"
else
  fail "self-closed tags and address cleaning: exit $rc, curl was asked for [$urls], out: $out"
fi

# A real dist/: the link is fetched with & for &amp;, and the run still exits 0.
site amp
mkdir "$S/dist"
printf '<a href="https://a.invalid/p?x=1&amp;y=2">a</a>\n<a href="https://b.invalid/q?x=1&#x26;y=2">b</a>\n' >"$S/dist/index.html"
run
if [ "$rc" -eq 0 ] && [ "$urls" = "$(printf 'https://a.invalid/p?x=1&y=2\nhttps://b.invalid/q?x=1&y=2')" ] \
   && printf '%s' "$out" | grep -q 'OK: 2 links healthy'; then
  ok "&amp; and &#x26; in a link reach the server as &; exit 0, 2 links healthy"
else
  fail "&amp; decoding: exit $rc, curl was asked for [$urls], out: $out"
fi

# The site's own links are dropped whatever their case, and by plain string: with site: 'https://Example.COM',
# a link to EXAMPLE.com, www.example.com or example.com:8080 is the site's own, but example-com is another host.
site own
printf "export default { site: 'https://Example.COM:8443' };\n" >"$S/astro.config.mjs"
mkdir "$S/dist"
printf '<a href="https://EXAMPLE.com/x">a</a>\n<a href="https://www.example.com/y">b</a>\n<a href="https://example.com:8080/z">c</a>\n<a href="https://example-com/o">d</a>\n<a href="https://a.invalid/p">e</a>\n' >"$S/dist/index.html"
run
if [ "$rc" -eq 0 ] && [ "$urls" = "$(printf 'https://a.invalid/p\nhttps://example-com/o')" ]; then
  ok "own links are dropped in any case; a host that differs by one character is not"
else
  fail "own host: exit $rc, curl was asked for [$urls], out: $out"
fi

# An IPv6 site: its own link (with a port) is dropped, another IPv6 host is not cut at its first colon.
site own6
printf "export default { site: 'https://[2001:db8::1]:8443' };\n" >"$S/astro.config.mjs"
mkdir "$S/dist"
printf '<a href="https://[2001:db8::1]:8443/x">a</a>\n<a href="https://[2001:db8::2]/e">b</a>\n' >"$S/dist/index.html"
run
if [ "$rc" -eq 0 ] && [ "$urls" = "https://[2001:db8::2]/e" ]; then
  ok "an IPv6 site: its own link is dropped, another IPv6 host is kept"
else
  fail "IPv6 own host: exit $rc, curl was asked for [$urls], out: $out"
fi

# new-website asks before the sweep: its command from SKILL.md counts the links the sweep would
# fetch, and fetches none. The commented-out address above the real one is not the site's.
# Expected by hand: the two a.invalid links; not the own link, not the dns-prefetch.
site count
printf "// site: 'https://old.example'\nexport default { site: 'https://example.com' };\n" >"$S/astro.config.mjs"
mkdir "$S/dist"
cp "$LS" "$S/scripts/"
printf '<link rel="dns-prefetch" href="https://c.invalid">\n<a href="https://example.com/own">o</a>\n<a href="https://a.invalid/p">a</a>\n<a href="https://a.invalid/q">b</a>\n<a href="https://a.invalid/p">c</a>\n' >"$S/dist/index.html"
: >"$T/curl.log"
out="$(cd "$S" && CURL_LOG="$T/curl.log" PATH="$T/stub:$PATH" bash -c "${step:-false}" 2>&1 </dev/null)"; rc=$?
if [ "$rc" -eq 0 ] && [ "$out" = 2 ] && [ ! -s "$T/curl.log" ]; then
  ok "new-website's count: 2 distinct external links, nothing fetched"
else
  fail "new-website's count: step [$step], exit $rc, out: $out, curl was asked for [$(cat "$T/curl.log")]"
fi
printf '<a href="https://example.com/own">o</a>\n' >"$S/dist/index.html"
out="$(cd "$S" && CURL_LOG="$T/curl.log" PATH="$T/stub:$PATH" /bin/bash scripts/check_external_links.sh --count 2>&1 </dev/null)"; rc=$?
if [ "$rc" -eq 0 ] && [ "$out" = 0 ]; then ok "a site that links only to itself counts 0"; else fail "count of 0: exit $rc, out: $out"; fi

# check_internal_links.sh on a built dist/ of six pages: "/", /about and /team (linked from "/" and
# from each other, so /about and /team have 2 inbound links each), /lp/spring and /lp/summer
# (exempt in orphan-exempt.txt) and /lost (not exempt); the last three have no inbound link.
# Plus the starter's 404 page, which nothing links to and which is never an orphan. /lost is built
# as lost/index.html (a page in a folder), and the file holds a commented-out '/lost' line,
# which exempts nothing. The site holds the real starter's spec and orphan-exempt.mjs, as a site
# built from the starter does.
# Expected by hand: orphans = /lost only; 2 pages with >=2 inbound links; exempt pages and /404 in neither list.
# il — runs the report from $S; sets rc, out (stdout), ilerr (stderr) and orph (the ORPHANS section).
il() {
  out="$(cd "$S" && bash "$IL" 2>"$T/il.err" </dev/null)"; rc=$?; ilerr="$(cat "$T/il.err")"
  orph="$(printf '%s\n' "$out" | sed -n '/^## ORPHANS/,/^## THIN/p')"
}
# Both words of the old-form warning, so a quiet run can be told from a warned one.
warned() { printf '%s' "$ilerr" | grep -q 'orphan-exempt.txt' && printf '%s' "$ilerr" | grep -q 'are not read'; }
site intlinks
mkdir -p "$S/dist" "$S/tests"
cp "$ASTRO/tests/orphans.spec.ts" "$S/tests/"
printf '<a href="/about">a</a><a href="/team">t</a>\n' >"$S/dist/index.html"
printf '<a href="/team">t</a>\n' >"$S/dist/about.html"
printf '<a href="/about">a</a>\n' >"$S/dist/team.html"
for pg in lp-spring lp-summer 404; do printf '<p>x</p>\n' >"$S/dist/$pg.html"; done
mkdir -p "$S/dist/lp" "$S/dist/lost" && mv "$S/dist/lp-spring.html" "$S/dist/lp/spring.html" && mv "$S/dist/lp-summer.html" "$S/dist/lp/summer.html" \
  && printf '<p>x</p>\n' >"$S/dist/lost/index.html"
printf '# unlinked on purpose\n/lp/spring  # the ad page\n/lp/summer\n# /lost\n' >"$S/orphan-exempt.txt"
il
if [ "$rc" -eq 0 ] && printf '%s' "$orph" | grep -q '^/lost$' && ! printf '%s' "$orph" | grep -q '/lp/\|/404' \
   && printf '%s' "$out" | grep -q 'ORPHANS.*(1)' && printf '%s' "$out" | grep -q '^## OK: 2 page(s)' && ! warned; then
  ok "internal links: pages in orphan-exempt.txt and /404 are no orphans; /lost (named only in a comment) is the one orphan; no warning"
else
  fail "internal links: exit $rc, out: $out, stderr: $ilerr"
fi

# A whole address, not a prefix: /x is exempt, but /x/y (an unlinked page under it) is still an orphan.
site prefix
mkdir -p "$S/dist/x"
printf '<p>home</p>\n' >"$S/dist/index.html"; printf '<p>x</p>\n' >"$S/dist/x.html"; printf '<p>y</p>\n' >"$S/dist/x/y.html"
printf '/x\n' >"$S/orphan-exempt.txt"
il
if [ "$rc" -eq 0 ] && printf '%s' "$orph" | grep -q '^/x/y$' && ! printf '%s' "$orph" | grep -q '^/x$' && printf '%s' "$out" | grep -q 'ORPHANS.*(1)'; then
  ok "internal links: /x in orphan-exempt.txt exempts /x only, not /x/y"
else
  fail "internal links, whole-line match: exit $rc, orphans: $orph"
fi

# Back to the first site, for the cases that change its list or its spec.
S="$T/intlinks"
# A bad line stops the run, naming file and line, whatever form the spec is in (new, old or none).
printf '/lp/spring\nnope\n' >"$S/orphan-exempt.txt"
spec_new="$S/tests/orphans.spec.ts"; spec_save="$T/orphans.spec.ts.real"; cp "$spec_new" "$spec_save"
for form in new old none; do
  case "$form" in
    new)  cp "$spec_save" "$spec_new" ;;
    old)  printf "const ORPHAN_EXEMPT = new Set<string>(['/lp/old']);\n" >"$spec_new" ;;
    none) rm -f "$spec_new" ;;
  esac
  il
  if [ "$rc" -eq 1 ] && printf '%s' "$ilerr" | grep -qF 'orphan-exempt.txt line 2: ' && ! printf '%s' "$out" | grep -q '^## ORPHANS'; then
    ok "internal links: a bad line in orphan-exempt.txt stops the run with file and line (spec: $form)"
  else
    fail "internal links, bad line, spec $form: exit $rc, out: $out, stderr: $ilerr"
  fi
done

# No file: no exemptions, exit 0 (a site with no unlinked pages needs none).
rm -f "$S/orphan-exempt.txt"; cp "$spec_save" "$spec_new"
il
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'ORPHANS.*(3)' && printf '%s' "$orph" | grep -q '^/lp/spring$' && ! warned; then
  ok "internal links: no orphan-exempt.txt means no exemptions, exit 0"
else
  fail "internal links, no file: exit $rc, out: $out, stderr: $ilerr"
fi

# A spec still in the old form (it holds ORPHAN_EXEMPT): a warning, exit 0, its list is not read,
# and the file, if there is one, still applies.
printf "const ORPHAN_EXEMPT = new Set<string>(['/lost', '/lp/summer']);\n" >"$spec_new"
printf '/lp/spring\n' >"$S/orphan-exempt.txt"
il
if [ "$rc" -eq 0 ] && warned && printf '%s' "$orph" | grep -q '^/lost$' && printf '%s' "$orph" | grep -q '^/lp/summer$' \
   && ! printf '%s' "$orph" | grep -q '^/lp/spring$'; then
  ok "internal links: an old-form spec warns on stderr, exit 0, its list is not read, the file still applies"
else
  fail "internal links, old-form spec: exit $rc, orphans: $orph, stderr: $ilerr"
fi

# No spec and no file: no exemptions, exit 0, no warning. No spec and a file: the entries apply.
rm -f "$spec_new" "$S/orphan-exempt.txt"
il
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'ORPHANS.*(3)' && ! warned; then
  ok "internal links: no spec and no file: no exemptions, exit 0, no warning"
else
  fail "internal links, no spec and no file: exit $rc, out: $out, stderr: $ilerr"
fi
printf '/lp/spring\n/lp/summer\n' >"$S/orphan-exempt.txt"
il
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'ORPHANS.*(1)' && printf '%s' "$orph" | grep -q '^/lost$' && ! warned; then
  ok "internal links: no spec, a file with entries: the entries apply"
else
  fail "internal links, no spec and a file: exit $rc, out: $out, stderr: $ilerr"
fi

# The script found without scripts/orphan-exempt.mjs (a site that took only the script): stops with
# a message that names the three files, not node's MODULE_NOT_FOUND.
cp "$spec_save" "$spec_new"; mv "$S/scripts/orphan-exempt.mjs" "$T/orphan-exempt.mjs.held"
il
if [ "$rc" -eq 1 ] && printf '%s' "$ilerr" | grep -qF 'scripts/orphan-exempt.mjs is missing' && ! printf '%s' "$ilerr$out" | grep -q 'MODULE_NOT_FOUND'; then
  ok "internal links: without scripts/orphan-exempt.mjs it stops and names the file"
else
  fail "internal links, module missing: exit $rc, out: $out, stderr: $ilerr"
fi
mv "$T/orphan-exempt.mjs.held" "$S/scripts/orphan-exempt.mjs"

# An exempt page that other pages do link to is a healthy page: it counts as OK.
printf '/lp/spring\n' >"$S/orphan-exempt.txt"
printf '<a href="/lp/spring">s</a>\n' >"$S/dist/about.html"; printf '<a href="/lp/spring">s</a><a href="/about">a</a>\n' >"$S/dist/team.html"
il
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '^## OK: 2 page(s)'; then
  ok "internal links: an exempt page with two inbound links counts as OK"
else
  fail "internal links, exempt page with inbound links: exit $rc, out: $out"
fi

# A commented-out old address above the real one: the real one counts.
site moved
printf "export default {\n  // site: 'https://old.example',\n  site: 'https://example.com',\n};\n" >"$S/astro.config.mjs"
mkdir "$S/dist"
printf '<a href="https://example.com/about">a</a><a href="https://old.example/x">o</a>\n' >"$S/dist/index.html"
printf '<p>x</p>\n' >"$S/dist/about.html"
run
il
if [ "$urls" = "https://old.example/x" ] && printf '%s' "$out" | grep -q 'ORPHANS.*(0)'; then
  ok "a commented-out old site: is not read: the new host is the own one in both reports"
else
  fail "commented-out site:, curl was asked for [$urls], internal out: $out"
fi

# The same host twice is no ambiguity.
site samehost
printf "export default { site: 'https://example.com', x: { site: 'https://www.example.com/' } };\n" >"$S/astro.config.mjs"
mkdir "$S/dist" && printf '<a href="https://example.com/about">a</a>\n' >"$S/dist/index.html"
run
if [ "$rc" -eq 0 ] && [ -z "$urls" ]; then ok "the same host twice (www too) is one site"; else fail "same host twice: exit $rc, asked [$urls], out: $out"; fi


# --- however a link is written ----------------------------------------------------------------
# Single quotes, no quotes, capitals (tag, attribute and scheme) and a line break inside the tag;
# inside <pre>, an unclosed <a>, an SVG xlink:href. Not links: data-href, a comment, a script string,
# an address quoted inside another attribute. Expected by hand: the eight a.invalid links, sorted.
site forms
mkdir "$S/dist"
cat >"$S/dist/index.html" <<'HTML'
<p><a href='https://a.invalid/1-single'>s</a> <a href=https://a.invalid/2-bare>b</a>
<A HREF="HTTPS://a.invalid/3-caps">c</A> <a
href="https://a.invalid/4-newline">n</a></p>
<pre><a href="https://a.invalid/5-pre">p</a></pre>
<div><a href="https://a.invalid/6-unclosed">u</div>
<svg><a xlink:href="https://a.invalid/7-svg"><text>x</text></a></svg>
<a data-href="https://b.invalid/data" href="https://a.invalid/8-real">d</a>
<a data-href="https://b.invalid/only-data">e</a>
<!-- <a href="https://b.invalid/comment">f</a> -->
<script>var s = '<a href="https://b.invalid/script">';</script>
<a title='href="https://b.invalid/title"'>g</a>
HTML
run
want="$(printf 'https://a.invalid/%s\n' 1-single 2-bare 3-caps 4-newline 5-pre 6-unclosed 7-svg 8-real)"
if [ "$rc" -eq 0 ] && [ "$urls" = "$want" ]; then
  ok "external links: every way of writing a link is read; data-href, comments, script and attribute text are not"
else
  fail "external link forms: exit $rc, curl was asked for [$urls], out: $out"
fi

# The internal report reads the same forms: a page linked only by one of them is no orphan.
site intforms
mkdir "$S/dist"
cat >"$S/dist/index.html" <<'HTML'
<a href='/single'>s</a> <a href=/bare>b</a> <A HREF="/caps">c</A> <a href='HTTPS://Example.com/absolute'>a</a>
<pre><a href="/in-pre">p</a></pre>
<!-- <a href="/commented">f</a> --> <a data-href="/data">d</a>
HTML
for pg in single bare caps absolute in-pre commented data; do printf '<p>x</p>\n' >"$S/dist/$pg.html"; done
il
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'ORPHANS.*(2)' && printf '%s' "$orph" | grep -q '^/commented$' && printf '%s' "$orph" | grep -q '^/data$'; then
  ok "internal links: single-quoted, unquoted, capital, absolute and <pre> links count; a comment and data-href do not"
else
  fail "internal link forms: exit $rc, out: $out, stderr: $ilerr"
fi

if [ "$fails" -ne 0 ]; then echo "$fails check(s) FAILED"; exit 1; fi
echo "all checks passed"
