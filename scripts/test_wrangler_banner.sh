#!/usr/bin/env bash
#
# test_wrangler_banner.sh — runs scripts/check_wrangler_banner.sh on copies of the starter's
# package.json and scripts/deploy.sh, each changed one way, and judges its exit status.
#
# Why: the check makes a Dependabot Wrangler bump fail until deploy.sh's header line names the new
# version, so someone looks again at what WRANGLER_HIDE_BANNER hides. These cases pin that it fails on the bump itself, on a header moved
# without the pin, on a range in place of an exact pin, and on a missing or doubled header line,
# and that it passes on the files as they are.
#
# Usage: bash scripts/test_wrangler_banner.sh
set -u
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
STARTER="$(dirname -- "$HERE")/skills/new-website/templates/astro"
T="$(mktemp -d "${TMPDIR:-/tmp}/wrangler-banner-test.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
trap 'rm -rf "$T"' EXIT
fails=0; n=0

# case <label> <expect: pass|fail> <perl edit of package.json or ""> <perl edit of deploy.sh or "">
case_() {
  local label="$1" expect="$2" ep="$3" ed="$4" out rc=0
  n=$((n + 1))
  cp "$STARTER/package.json" "$T/package.json" && cp "$STARTER/scripts/deploy.sh" "$T/deploy.sh" \
    || { echo "FAIL — $label: could not copy the starter's files."; fails=$((fails + 1)); return; }
  [ -z "$ep" ] || perl -0pi -e "$ep" "$T/package.json"
  [ -z "$ed" ] || perl -0pi -e "$ed" "$T/deploy.sh"
  if [ -n "$ep$ed" ] && cmp -s "$T/package.json" "$STARTER/package.json" && cmp -s "$T/deploy.sh" "$STARTER/scripts/deploy.sh"; then
    echo "FAIL — $label: the edit changed nothing, so this case tests nothing."; fails=$((fails + 1)); return
  fi
  out="$(bash "$HERE/check_wrangler_banner.sh" "$T/package.json" "$T/deploy.sh" 2>&1)" || rc=$?
  if { [ "$expect" = pass ] && [ "$rc" = 0 ]; } || { [ "$expect" = fail ] && [ "$rc" != 0 ]; }; then
    echo "ok   $label"
  else
    echo "FAIL — $label: expected $expect, got exit $rc:"; printf '%s\n' "$out" | sed 's/^/  | /'; fails=$((fails + 1))
  fi
}

case_ "the starter as it is passes" pass "" ""
case_ "a Wrangler bump with the header line unmoved fails" fail 's/("wrangler":\s*")\d+\.\d+\.\d+/${1}9.9.9/' ""
case_ "a header moved without the pin fails" fail "" 's/Read in Wrangler \d+\.\d+\.\d+,/Read in Wrangler 9.9.9,/'
case_ "a range in place of an exact pin fails" fail 's/("wrangler":\s*")(\d)/${1}^$2/' ""
case_ "a deploy.sh with no header line fails" fail "" 's/Read in Wrangler \d+\.\d+\.\d+,/Read in Wrangler,/'
case_ "a second header line fails" fail "" 's/^(# Read in Wrangler [^\n]*\n)/$1$1/m'

if [ "$fails" = 0 ]; then echo "test_wrangler_banner.sh: all $n cases passed"; else echo "test_wrangler_banner.sh: $fails of $n cases failed"; exit 1; fi
