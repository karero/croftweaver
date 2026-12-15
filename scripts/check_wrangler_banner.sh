#!/usr/bin/env bash
#
# check_wrangler_banner.sh — fails when the starter's pinned Wrangler is not the version named in
# scripts/deploy.sh's "Read in Wrangler X.Y.Z," header line.
#
# Why: deploy.sh runs Wrangler with WRANGLER_HIDE_BANNER=true, which also hides Wrangler's own
# warnings (Node version, deprecations). A Dependabot bump changes only package.json and the
# lockfile, so this makes that bump fail until someone moves the header line to the new version.
# It cannot tell whether they re-read what the variable hides; its failure message asks them to.
#
# Usage: bash scripts/check_wrangler_banner.sh [package.json] [deploy.sh]   (default: the starter's)
set -u
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
STARTER="$(dirname -- "$HERE")/skills/new-website/templates/astro"
pkg="${1:-$STARTER/package.json}"
dep="${2:-$STARTER/scripts/deploy.sh}"
fail() { echo "FAIL — check_wrangler_banner: $*"; exit 1; }
[ -f "$pkg" ] && [ -f "$dep" ] || fail "cannot read $pkg or $dep."

pins="$(sed -n -E 's/^[[:space:]]*"wrangler":[[:space:]]*"([^"]*)".*$/\1/p' "$pkg")"
[ "$(printf '%s\n' "$pins" | grep -c .)" = 1 ] || fail "expected one \"wrangler\" entry in $pkg, found: ${pins:-none}."
printf '%s\n' "$pins" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$' \
  || fail "wrangler is \"$pins\" in $pkg; the starter pins it exactly, so this check knows which version was read."
read_in="$(sed -n -E 's/^#.*Read in Wrangler ([0-9]+\.[0-9]+\.[0-9]+),.*$/\1/p' "$dep")"
[ "$(printf '%s\n' "$read_in" | grep -c .)" = 1 ] || fail "expected one \"Read in Wrangler X.Y.Z,\" header line in $dep, found: ${read_in:-none}."
[ "$read_in" = "$pins" ] || fail "Wrangler is pinned at $pins, but deploy.sh's header was read against $read_in. Read what WRANGLER_HIDE_BANNER hides in $pins's wrangler-dist/cli.js (printWranglerBanner, and the command runner's deprecation and status messages), update the header's list, and set it to \"Read in Wrangler $pins,\"."
echo "ok   check_wrangler_banner: deploy.sh's \"Read in Wrangler\" line names the pinned Wrangler $pins"
