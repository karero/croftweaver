#!/usr/bin/env bash
#
# test_team_setup_rulesets.sh — runs the two ruleset blocks of skills/website-team-setup/SKILL.md
# as written, with a stand-in gh, under bash and (where there is one) zsh.
#
# Why it exists: each block counted the rulesets of that name and then sent the POST whatever
# the count was, so pasting the whole block made a second ruleset.
#
# Usage: bash scripts/test_team_setup_rulesets.sh
set -u
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SKILL="$(dirname -- "$HERE")/skills/website-team-setup/SKILL.md"
T="$(mktemp -d "${TMPDIR:-/tmp}/rulesets-test.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
trap 'rm -rf "$T"' EXIT
fails=0
ok()   { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails+1)); }

# One file per ```bash block that POSTs a ruleset: block.1, block.2, ...
awk -v dir="$T" '
  /^```bash$/ { b = ""; in_b = 1; next }
  in_b && /^```$/ { in_b = 0; if (index(b, "-X POST \"repos/$OWNER/$REPO/rulesets\"")) { f = dir "/block." ++n; printf "%s", b >f; close(f) }; next }
  in_b { b = b $0 "\n" }' "$SKILL"
if [ -f "$T/block.1" ] && [ -f "$T/block.2" ] && [ ! -f "$T/block.3" ]; then
  ok "found the two ruleset blocks"
else
  fail "expected exactly two bash blocks that POST a ruleset"
fi

# gh: answers the count with $COUNT, records a POST and its body, says nothing else. "fail" is what
# gh 2.108.0 did for a repository that does not exist: the error body on stdout, exit 1.
ERRBODY="$HERE/tests/fixtures/team-setup/gh-2.108.0_rulesets-404.json"
[ -s "$ERRBODY" ] || { echo "FAIL — captured gh error body missing: $ERRBODY"; exit 1; }
mkdir "$T/stub" \
  && printf '#!/bin/sh\ncase "$*" in\n  *"-X POST"*) echo post >>"$GH_LOG"; cat >"$GH_BODY" ;;\n  *length*) echo "$*" >>"$GH_COUNT"; [ "$COUNT" = fail ] && { cat "$ERRBODY"; exit 1; }; echo "$COUNT" ;;\nesac\n' >"$T/stub/gh" \
  && chmod +x "$T/stub/gh" \
  || { echo "FAIL — could not build the stand-in gh."; exit 1; }

shells=(bash)
if command -v zsh >/dev/null 2>&1; then shells+=(zsh); else echo "skip — no zsh here: the blocks run under bash only"; fi
for block in "$T"/block.*; do
  [ -f "$block" ] || continue
  name="$(grep -m1 '"name":' "$block" | sed -E 's/.*"name": "([^"]*)".*/\1/')"
  for sh in "${shells[@]}"; do
    for count in 0 1 2 fail; do
      : >"$T/gh.log"; : >"$T/body"; : >"$T/count"
      OWNER=o REPO=r COUNT="$count" GH_LOG="$T/gh.log" GH_BODY="$T/body" GH_COUNT="$T/count" ERRBODY="$ERRBODY" PATH="$T/stub:$PATH" "$sh" "$block" >"$T/out" 2>&1
      posts="$(grep -c . "$T/gh.log")"
      # The count must ask for this block's own name, on one page of up to 100 rulesets.
      [ "$(cat "$T/count")" = "api repos/o/r/rulesets?per_page=100 --jq map(select(.name==\"$name\")) | length" ] \
        || fail "$sh, $name: count $count asked for: $(cat "$T/count")"
      if [ "$count" = 0 ]; then
        if [ "$posts" = 1 ] && grep -qF "\"name\": \"$name\"" "$T/body"; then
          ok "$sh, $name: count 0 creates it, once, with its body"
        else
          fail "$sh, $name: count 0 sent $posts POSTs: $(cat "$T/out")"
        fi
      elif [ "$posts" = 0 ] && grep -qF 'Not created' "$T/out"; then
        ok "$sh, $name: count $count creates nothing and says so"
      else
        fail "$sh, $name: count $count sent $posts POSTs: $(cat "$T/out")"
      fi
    done
  done
  # Pasted into an interactive zsh, "#" starts no comment: an apostrophe in one opens a quote and nothing runs.
  if grep -q "^[[:space:]]*#.*'" "$block"; then
    fail "$name: a comment line holds an apostrophe"
  else
    ok "$name: no apostrophe in a comment line"
  fi
done

if [ "$fails" -ne 0 ]; then echo "$fails check(s) FAILED"; exit 1; fi
echo "all checks passed"
