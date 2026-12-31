#!/usr/bin/env bash
#
# test_keystatic_github.sh — a kit site with Keystatic's GitHub mode, set up as the keystatic-setup
# skill says, then built and checked: what a deploy would take, what a Worker answers, what the
# admin does. It enters through the site's own commands and the skill's own wrapper file.
#
# Needs node, npm, git, curl, Playwright's Chromium (`npx playwright install chromium`) and the
# network for npm. CI runs it (template-tests.yml, job keystatic-github); `make check` does not.
#
# Usage: bash scripts/test_keystatic_github.sh
set -u
# A git hook, or git rebase --exec in a linked worktree, sets GIT_DIR: clear git's own variables,
# or the git calls below act on the caller's repository.
unset $(git rev-parse --local-env-vars 2>/dev/null)
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT="$(dirname -- "$HERE")"
TEMPLATES="$ROOT/skills/new-website/templates"
FIX="$HERE/tests/fixtures/keystatic-github"
SKILL="$ROOT/skills/keystatic-setup/SKILL.md"
WRAPPER="$ROOT/skills/keystatic-setup/templates/keystatic-github.mjs"
ASTRO_ICON="$ROOT/skills/new-website/scripts/tests/fixtures/favicon/astro-minimal-favicon-f157bd1c.svg"

# The versions the site gets, and the date npm resolves their own packages at. Change them here.
ADAPTER=14.4.11
BEFORE=2026-12-28
PACKAGES=("@astrojs/cloudflare@$ADAPTER" @keystatic/core@0.6.10 @keystatic/astro@6.0.0
  @astrojs/react@7.1.11 @astrojs/markdoc@2.1.7 react@19.3.1 react-dom@19.3.1
  @types/react@19.3.4 @types/react-dom@19.3.0)
# The line of the skill's step 4, used as written there.
RUN_WORKER_FIRST='"run_worker_first": ["/keystatic", "/keystatic/*", "/api/keystatic/*"]'
SECRET=made-up-keystatic-test-secret-0123456789
export WRANGLER_SEND_METRICS=false ASTRO_TELEMETRY_DISABLED=1

T="$(mktemp -d "${TMPDIR:-/tmp}/keystatic-github-test.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
server=
stop_server() { [ -n "$server" ] || return 0; kill "$server" 2>/dev/null; wait "$server" 2>/dev/null; server=; }
trap 'stop_server; rm -rf "$T"' EXIT
SITE="$T/dev"  # called dev: a build given `--root dev` must not be taken for `astro dev`

fails=0
ok() { printf 'ok   %s\n' "$1"; }
bad() { # <name> [log to show the end of]
  printf 'FAIL %s\n' "$1"; fails=$((fails+1))
  [ -z "${2:-}" ] || tail -n 40 "$2" | sed 's/^/     /'
}
check() { # <name> <command…>: the command must succeed
  local name="$1"; shift
  if "$@" >"$T/log" 2>&1; then ok "$name"; else bad "$name" "$T/log"; fi
}
setup() { # <command…>: a failed step ends the test
  "$@" >"$T/setup.log" 2>&1 && return 0
  echo "FAIL — setup: $*"; tail -n 40 "$T/setup.log"; exit 1
}
edit() { # <file> <perl program>: an edit that changes nothing ends the test
  cp "$1" "$T/unedited" && perl -pi -e "$2" "$1" && ! cmp -s "$1" "$T/unedited" && return 0
  echo "FAIL — setup: '$2' changed nothing in $1"; exit 1
}
astro() { node "$SITE/node_modules/astro/bin/astro.mjs" "$@"; }
dry_run() { # leaves wrangler's words, without colours, in $T/dry.log
  local rc
  node node_modules/wrangler/bin/wrangler.js deploy --dry-run >"$T/dry.raw" 2>&1; rc=$?
  perl -pe 's/\e\[[0-9;]*m//g' "$T/dry.raw" >"$T/dry.log"
  return $rc
}
start() { # <command…>: runs it on a free port in the background until that port answers
  port="$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')"
  "$@" --port "$port" >"$T/server.log" 2>&1 &
  server=$!
  for _ in $(seq 1 120); do
    curl -s -o /dev/null --max-time 30 "http://127.0.0.1:$port/" && return 0
    kill -0 "$server" 2>/dev/null || return 1
    sleep 0.5
  done
  return 1
}
answers() { # <name> <path> <status>: asked as a browser's navigation asks
  local got
  got="$(curl -s -o /dev/null --max-time 60 -w '%{http_code}' -H 'Sec-Fetch-Mode: navigate' "http://127.0.0.1:$port$2")"
  if [ "$got" = "$3" ]; then ok "$1"; else bad "$1 (answered $got, expected $3)" "$T/server.log"; fi
}
headers() { curl -s -D - -o /dev/null --max-time 60 -H 'Sec-Fetch-Mode: navigate' "http://127.0.0.1:$port$1" | tr -d '\r'; }
no_frame() { # <name> <path> <status>: the answer has that status and forbids framing in both headers
  local got; got="$(headers "$2")"
  if [ "$(awk 'NR == 1 { print $2 }' <<<"$got")" = "$3" ] && grep -qix 'x-frame-options: DENY' <<<"$got" &&
     grep -qix "content-security-policy: frame-ancestors 'none'" <<<"$got"; then ok "$1"
  else bad "$1: not $3 with the frame rule on $2"; printf '%s\n' "$got" | sed 's/^/     /'; fi
}
cookie() { # <name> <path> <cookie>: the answer sets that cookie once, exactly so; RANDOM and DATE stand for what varies
  local got; got="$(headers "$2" | perl -ne 's/^set-cookie: //i or next; s/^ks-[0-9a-f]+=/ks-RANDOM=/; s/; Expires=\w{3}, [^;]+ GMT;/; Expires=DATE;/; print')"
  if [ "$(grep -i "^${3%%=*}=" <<<"$got")" = "$3" ]; then ok "$1"; else bad "$1"; printf '%s\n' "$got" | sed 's/^/     /'; fi
}

# --- what the skill says --------------------------------------------------------------------
named="$(grep -oE '@astrojs/cloudflare@[0-9]+(\.[0-9]+)*' "$SKILL" | sort -u)"
if [ "$named" = "@astrojs/cloudflare@$ADAPTER" ]; then ok "the skill installs the adapter version this test builds with"
else bad "the skill names '$named', this test builds with $ADAPTER"; fi
check "the skill holds the branch prefix line" grep -qF "branchPrefix: 'edit/'" "$SKILL"
check "the skill holds the run_worker_first line" grep -qF -- "$RUN_WORKER_FIRST" "$SKILL"

# --- the site -------------------------------------------------------------------------------
mkdir -p "$SITE" || { echo "FAIL — could not create $SITE."; exit 1; }
tar -C "$TEMPLATES/astro" --exclude=./node_modules --exclude=./dist --exclude=./.astro \
    --exclude=./.wrangler --exclude=./test-results --exclude=./.env -cf - . | tar -C "$SITE" -xf - \
  && cp "$TEMPLATES/.gitignore" "$SITE/.gitignore" \
  || { echo "FAIL — could not copy the starter."; exit 1; }
cd "$SITE" || { echo "FAIL — cannot cd to $SITE."; exit 1; }
setup git init -q -b main
setup git config user.email test@example.com
setup git config user.name test
setup npm ci --no-audit --no-fund
setup npm install --save-exact "--before=$BEFORE" --no-audit --no-fund "${PACKAGES[@]}"

setup cp "$WRAPPER" scripts/keystatic-github.mjs
setup cp "$FIX/astro.config.mjs" "$FIX/keystatic.config.ts" .
setup cp "$FIX/content.config.ts" src/content.config.ts
setup mkdir -p src/content/news src/pages/news
setup cp "$FIX/opening-hours.mdoc" src/content/news/opening-hours.mdoc
setup cp "$FIX/news-page.astro" 'src/pages/news/[slug].astro'
edit wrangler.jsonc 's|("not_found_handling": "404-page")$|$1,\n    '"$RUN_WORKER_FIRST"'|'
# What the starter's own tests ask of any new page.
edit tests/_helpers.ts 's|^  \x27/\x27,$|  \x27/\x27,\n  \x27/news/opening-hours\x27,|'
edit tests/seo.spec.ts 's|(OWN_CARD_EXEMPT = new Set<string>\(\[)|$1\x27/news/opening-hours\x27, |'
edit public/llms.txt 's|^(- \[Home\].*)$|$1\n- [Opening hours](https://example.com/news/opening-hours): when the shop is open.|'
edit src/pages/index.astro 's|^(\s*<p>Contact:)|    <p><a href="/news/opening-hours">Opening hours</a></p>\n$1|'
edit src/config.ts 's|^  name: \x27Example\x27,|  name: \x27Example Site\x27,|'
setup node scripts/make-icons.mjs --setup
setup git add -A
setup git commit -qm start

# --- built as the site's own CI builds it: no .env ------------------------------------------
check "npm run verify passes without .env, as in the site's CI" npm run verify

printf 'KEYSTATIC_GITHUB_CLIENT_ID=made-up-client-id\nKEYSTATIC_GITHUB_CLIENT_SECRET=%s\nKEYSTATIC_SECRET=%s\nPUBLIC_KEYSTATIC_GITHUB_APP_SLUG=made-up-app\n' \
  "$SECRET" "$SECRET" >.env || { echo "FAIL — could not write .env."; exit 1; }

# --- built as the pre-push hook builds it ---------------------------------------------------
check "npm run verify passes" npm run verify

if dry_run; then ok "a dry-run deploy passes"; else bad "a dry-run deploy passes" "$T/dry.log"; fi
if grep -qE 'from the assets directory .*/dist$' "$T/dry.log"; then ok "it uploads dist/"
else bad "the assets folder is not dist/" "$T/dry.log"; fi
if grep -qE 'Total \([0-9]+ modules\)' "$T/dry.log"; then ok "it takes the Worker's code"
else bad "no modules listed: there is no Worker" "$T/dry.log"; fi
if [ "$(grep -oE 'env\.[A-Za-z0-9_]+' "$T/dry.log" | sort -u)" = env.ASSETS ]; then ok "env.ASSETS is the only binding"
else bad "env.ASSETS is not the only binding" "$T/dry.log"; fi
if [ ! -e dist/server ]; then ok "there is no dist/server"; else bad "dist/server exists"; fi
if [ ! -e .cloudflare ]; then ok "there is no .cloudflare folder"; else bad "the build left a .cloudflare folder, which can stop wrangler deploy"; fi

holding="$(grep -rlF --exclude-dir=node_modules -- "$SECRET" . | LC_ALL=C sort)"
if [ "$holding" = $'./.env\n./.wrangler/server/.dev.vars' ]; then ok "the build copies the secret to .wrangler/server/.dev.vars and nowhere else"
else bad "the secret is in: $(echo $holding)"; fi
check "git ignores that copy" git check-ignore -q .wrangler/server/.dev.vars

if start node node_modules/wrangler/bin/wrangler.js dev --ip 127.0.0.1; then
  answers "the Worker: /keystatic answers a browser" /keystatic 200
  answers "the Worker: the login redirects to GitHub" /api/keystatic/github/login 307
  no_frame "the frame rule: the admin" /keystatic 200
  no_frame "the frame rule: a page below it" /keystatic/branch/main 200
  no_frame "the frame rule: the login's redirect" '/api/keystatic/github/login?from=branch/main' 307
  no_frame "the frame rule: a refused sign-in" '/api/keystatic/github/oauth/callback?error=x&error_description=made-up' 400
  no_frame "the frame rule: an unknown API address" /api/keystatic/nope 404
  no_frame "the frame rule: a refresh without a login" /api/keystatic/github/refresh-token 401
  no_frame "the frame rule: logout" /api/keystatic/github/logout 307
  cookie "the login keeps its state cookie" '/api/keystatic/github/login?from=branch/main' 'ks-RANDOM=branch%2Fmain; Max-Age=86400; Path=/; Expires=DATE; HttpOnly; Secure; SameSite=Lax'
  # Logout sets two cookies on one redirect, as the return from GitHub does, and needs no GitHub.
  cookie "logout clears the access token" /api/keystatic/github/logout 'keystatic-gh-access-token=; Max-Age=0; Path=/; Expires=DATE; Secure; SameSite=Lax'
  cookie "logout clears the refresh token" /api/keystatic/github/logout 'keystatic-gh-refresh-token=; Max-Age=0; Path=/; Expires=DATE; Secure; SameSite=Lax'
  NODE_PATH="$SITE/node_modules" node "$FIX/picker.cjs" "http://127.0.0.1:$port" || fails=$((fails+1))
else
  bad "wrangler dev did not answer" "$T/server.log"
fi
stop_server

# --- a site with its own middleware and its own page from the Worker -------------------------
setup cp "$FIX/site-middleware.ts" src/middleware.ts
setup cp "$FIX/live.astro" src/pages/live.astro
setup cp "$FIX/early.ts" src/early.ts
edit astro.config.mjs 's|integrations: \[|integrations: [{ name: \x27early\x27, hooks: { \x27astro:config:setup\x27: (s) => s.addMiddleware({ order: \x27pre\x27, entrypoint: new URL(\x27./src/early.ts\x27, import.meta.url) }) } }, |'
edit wrangler.jsonc 's|"run_worker_first": \[|"run_worker_first": ["/live", |'
setup astro build
if start node node_modules/wrangler/bin/wrangler.js dev --ip 127.0.0.1; then
  answers "own middleware: the site's own page answers" /live 200
  if grep -qi 'frame' <<<"$(headers /live)"; then bad "own middleware: the site's own page got the frame rule"
  else ok "own middleware: the site's own page is left alone"; fi
  no_frame "own middleware: the admin" /keystatic 200
  if grep -qix "content-security-policy: object-src 'none'" <<<"$(headers /keystatic)"; then ok "own middleware: its policy stays beside ours"
  else bad "own middleware: its policy is gone"; fi
  no_frame "own middleware: an answer it gives early" /keystatic/blocked 401
  no_frame "own middleware: an answer of another integration's" /keystatic/cached 200
  # The admin answers that address with 200 and the rule too, so the body says whose answer it was.
  if [ "$(curl -s --max-time 60 "http://127.0.0.1:$port/keystatic/cached")" = 'from its cache' ]; then ok "own middleware: that answer is the other integration's"
  else bad "own middleware: the other integration's middleware did not answer /keystatic/cached"; fi
  answers "own middleware: its redirect still works" /keystatic/moved 302
else
  bad "wrangler dev did not answer with the site's own middleware" "$T/server.log"
fi
stop_server
setup git checkout -q -- wrangler.jsonc astro.config.mjs
setup rm src/middleware.ts src/pages/live.astro src/early.ts

# --- the kit's own checks -------------------------------------------------------------------
check "tests/check_deploy.sh passes" bash tests/check_deploy.sh
check "tests/check_ship_push.sh passes" bash tests/check_ship_push.sh
check "tests/check_analytics_gate.sh passes, analytics off" bash tests/check_analytics_gate.sh
host="$(sed -nE "s/^[[:space:]]*scriptHost:[[:space:]]*['\"]([^'\"]*)['\"].*/\1/p" src/config.ts)"; host="${host%/}"
edit src/config.ts 's|^export const USE_ANALYTICS = false;|export const USE_ANALYTICS = true;|'
export host
edit public/_headers 'if (/^\s*Content-Security-Policy:/) { s/(\bscript-src [^;]*)/$1 $ENV{host}/; s/(\bconnect-src [^;]*)/$1 $ENV{host}/ }'
check "tests/check_analytics_gate.sh passes, analytics on" bash tests/check_analytics_gate.sh
check "that check leaves no built Worker, as the skill says" test ! -e .wrangler/server
setup git checkout -q -- src/config.ts public/_headers

# --- what must not get through --------------------------------------------------------------
setup cp "$ASTRO_ICON" public/favicon.svg
if ! npm run build >"$T/log" 2>&1 && grep -qF "Astro's default icon" "$T/log" && [ ! -e dist ]; then
  ok "a build with Astro's icon is refused and leaves no dist/"
else bad "a build with Astro's icon is not refused" "$T/log"; fi
if ! dry_run; then ok "after it, a deploy finds nothing to upload"; else bad "after it, a deploy still uploads" "$T/dry.log"; fi
setup git checkout -q -- public/favicon.svg

old_file_goes() { # <name> <folder to build from> [astro build's arguments…]
  local name="$1" from="$2"; shift 2
  setup mkdir -p "$SITE/.wrangler/server/chunks"
  setup touch "$SITE/.wrangler/server/chunks/old.mjs"
  if (cd "$from" && astro build "$@") >"$T/log" 2>&1 && [ ! -e "$SITE/.wrangler/server/chunks/old.mjs" ]; then ok "$name"
  else bad "$name" "$T/log"; fi
}
old_file_goes "an old Worker file is gone after a build" "$SITE"
old_file_goes "the same with --mode dev" "$SITE" --mode dev
old_file_goes "the same with --root dev, from the folder above" "$T" --root dev

stops() { # <what>: the build ends in the guard's error and leaves no file in dist/
  if ! astro build >"$T/log" 2>&1 && grep -qF 'landed in the public folder' "$T/log" \
     && [ -z "$(find dist -type f 2>/dev/null)" ]; then
    ok "$1"
  else bad "not stopped: $1" "$T/log"; fi
  setup git checkout -q -- scripts/keystatic-github.mjs astro.config.mjs
  setup rm -rf public/server
}
edit scripts/keystatic-github.mjs 's|, server: \x27\.\./\.wrangler/server/\x27||'
stops "without the server folder setting the build stops"
edit scripts/keystatic-github.mjs 's|server: \x27\.\./\.wrangler/server/\x27|server: \x27./_worker/\x27|'
stops "with the server folder set to dist/_worker/ it stops"
edit astro.config.mjs 's|^(export default githubMode\(defineConfig\(\{)$|$1\n  outDir: \x27./dist/sub/\x27,|'
stops "with outDir below dist/ it stops"
setup mkdir -p public/server
setup touch public/server/entry.mjs
stops "with a Worker entry in dist/server/ it stops, whatever the setting says"

# An update moves one of Keystatic's routes, and a page of the site's own is still at the old address.
moved=node_modules/@keystatic/astro/dist/keystatic-astro.js
setup cp "$moved" "$T/keystatic-astro.js"
for at in /keystatic /api/keystatic; do
  setup mkdir -p "src/pages$at"
  setup cp "$FIX/live.astro" "src/pages$at/help.astro"
  edit "$moved" 's|([\x27"])'"$at"'/\[\.\.\.params\]|$1/elsewhere/[...params]|'
  if ! astro build >"$T/log" 2>&1 && grep -qF "Keystatic's routes are not where they were" "$T/log"; then ok "an update that moves $at stops the build"
  else bad "not stopped: an update that moves $at" "$T/log"; fi
  setup cp "$T/keystatic-astro.js" "$moved"
  setup rm -r "src/pages$at"
done
setup rmdir src/pages/api

# --- astro dev ------------------------------------------------------------------------------
# --ignore-lock keeps it in the foreground where Astro would move it to the background (run by an AI agent).
if start node node_modules/astro/bin/astro.mjs dev --ignore-lock --host 127.0.0.1; then
  answers "astro dev: the login redirects to GitHub" /api/keystatic/github/login 307
else
  bad "astro dev did not answer" "$T/server.log"
fi
stop_server

# --- the skill's removal steps --------------------------------------------------------------
setup cp "$FIX/astro.config.removed.mjs" astro.config.mjs
setup rm scripts/keystatic-github.mjs
edit keystatic.config.ts 's|storage: \{ kind: \x27github\x27[^}]*\}|storage: { kind: \x27local\x27 }|'
edit wrangler.jsonc '$_ = "" if /"run_worker_first"/'
setup npm uninstall --no-audit --no-fund @astrojs/cloudflare
setup rm -rf .wrangler/server .wrangler/deploy
check "removed: the build passes" npm run build
# Also CI's only check that Wrangler accepts the starter as plain files: keep it if this test is trimmed.
if dry_run && ! grep -qF 'redirected Wrangler configuration' "$T/dry.log" && ! grep -qE 'modules\)' "$T/dry.log" \
   && grep -qF 'No bindings found' "$T/dry.log"; then ok "removed: a deploy takes files only"
else bad "removed: a deploy still takes the Worker" "$T/dry.log"; fi
check "removed: the page made from the .mdoc entry is still built" test -f dist/news/opening-hours.html

if [ "$fails" -ne 0 ]; then echo "✗ Keystatic GitHub mode: $fails check(s) failed"; exit 1; fi
echo "✓ Keystatic GitHub mode: every check passed"
