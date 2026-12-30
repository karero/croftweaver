#!/usr/bin/env bash
# Copies the bundled skills into a new site; fails unless all asked for are there and none is a link.
# usage: copy-skills.sh <the site's skills folder, no / at the end> [optional skill …]
set -euo pipefail
ALWAYS='website-positioning website-positioning-check website-content-guide website-seo-geo
website-design-system website-testimonials website-qa website-review ai-seo schema-markup
seo-audit site-architecture customer-research copywriting image outgoing-link-audit
internal-link-audit og-images website-permissions search-console-setup business-listings-setup
website-motion website-story website-scorecard website-brand-kit website-tagline
website-new-page website-launch-check website-team-setup'
OPTIONAL='keystatic-setup astro-i18n-setup website-contact-form website-hero-carousel'
# Toolkit tests that stay behind. whats-new.sh holds the same line; a test compares them.
LEFT_BEHIND='internal-link-audit/scripts/tests website-brand-kit/scripts/tests website-launch-check/scripts/tests website-motion/tests website-new-page/scripts/tests'

usage="usage: copy-skills.sh <the site's skills folder, no / at the end> [optional skill …]"
# A path ending in / would hide a linked folder from the check below.
case "${1:-}" in ''|*/) echo "$usage" >&2; exit 2 ;; esac
dest="$1"; shift
[ ! -L "$dest" ] || { echo "error: $dest is a link, not a folder: nothing copied." >&2; exit 1; }
for s in "$@"; do
  known=''
  for o in $OPTIONAL; do [ "$s" != "$o" ] || known=1; done
  [ -n "$known" ] || { echo "error: '$s' is not an optional skill; these are: $OPTIONAL" >&2; exit 2; }
done
# Not `pwd -P`: make install links each skill on its own, so its siblings sit beside the link.
from="$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)"
had=1; [ -d "$dest" ] || had=''
mkdir -p "$dest"
# The skills folder and the one that holds it (.claude) must not be links, however the path is
# spelled: from two levels up, the path as named and the real one must agree. Links higher up
# are fine (/tmp on a Mac is one).
named="$(CDPATH='' cd -- "$dest" && pwd -L)"
real="$(CDPATH='' cd -P -- "$dest" && pwd -P)"
site="${named%/*/*}"
if [ "$real" != "$(CDPATH='' cd -- "$site" && pwd -P)${named#"$site"}" ]; then
  [ -n "$had" ] || rmdir "$dest"
  echo "error: $dest is reached through a link (it is really $real): no skills copied." >&2; exit 1
fi
tmp="$(mktemp -d "$dest/.copy.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
failed='' n=0
for s in $ALWAYS "$@"; do
  if [ -L "$dest/$s" ]; then continue # named below
  elif [ -e "$dest/$s" ]; then
    if [ ! -f "$dest/$s/SKILL.md" ]; then failed="$failed $s (there, but without SKILL.md);"
    elif ! links="$(find "$dest/$s" -type l)" || [ -n "$links" ]; then failed="$failed $s (there, with a link inside or unreadable);"
    else echo "kept $s: it is already there"; n=$((n + 1)); fi
  # Copied aside and moved into place, so a copy that stops half-way is not taken for a skill.
  elif [ -f "$from/$s/SKILL.md" ] && cp -RL "$from/$s" "$tmp/$s"; then
    for l in $LEFT_BEHIND; do case "$l" in "$s"/*) rm -rf "${tmp:?}/$l" ;; esac; done
    mv "$tmp/$s" "$dest/$s"; n=$((n + 1))
  else failed="$failed $s (not copied from $from);"; fi
done
# Any link, asked for or not, would leave the site pointing outside itself.
for p in "$dest"/* "$dest"/.[!.]* "$dest"/..?*; do
  [ ! -L "$p" ] || failed="$failed ${p##*/} (a link, not a folder);"
done
[ -z "$failed" ] || { echo "error: the skills are not all in place:$failed fix that and run this again." >&2; exit 1; }
echo "all $n skills asked for are in $dest"
