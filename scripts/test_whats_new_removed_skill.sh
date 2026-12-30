#!/usr/bin/env bash
#
# test_whats_new_removed_skill.sh — drives scripts/whats-new.sh against throwaway sites, one
# of which bundles a skill the suite has since removed.
#
# Why it exists: for such a site the report listed the skill like any other update and told
# the reader to refresh. `--refresh` then stopped with "removed upstream" and left the stamp
# where it was, so the same report came back every time and only the error said how to end
# it (delete the copy, or list it in REFRESH-KEEP). These cases pin what the report says for
# a removed skill, that the two ways out still work, and that a site with only ordinary
# updates reads exactly as before.
#
# Cases 9 and 10 pin the two folders a site never gets, the toolkit's own tests of the brand
# kit and of website-motion. A refresh must not bring them back, a change inside them alone
# must not tell a site to refresh, and new-website's copy step (run here as SKILL.md writes
# it) must leave them out. Case 10 also pins that step's copy script: every skill arrives or
# the step fails. Another skill's tests still travel: wordpress-inspector's SKILL.md runs its own.
#
# It enters the way a reader does: it runs whats-new.sh on a site folder, and judges what
# the report prints and what exit status and stamp come back.
#
# Usage: bash scripts/test_whats_new_removed_skill.sh
set -u
if ! command -v git >/dev/null 2>&1; then
  # A zip recipient without git should not fail `make check` over this test.
  echo "SKIP: test_whats_new_removed_skill.sh needs git (it builds a throwaway suite and sites)"
  exit 0
fi
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
T="$(mktemp -d "${TMPDIR:-/tmp}/whats-new-removed.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
trap 'rm -rf "$T"' EXIT
# Hermetic: a developer's global commit.gpgsign, hooksPath or templateDir must not decide
# whether this test passes.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
git="git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -c commit.gpgsign=false -c core.hooksPath=/dev/null"
fails=0
check() { if "${@:2}"; then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fails=$((fails+1)); fi; }
has() { grep -Fq -- "$2" <<<"$1"; }          # has "$text" "needle"
lacks() { ! grep -Fq -- "$2" <<<"$1"; }

# A suite with three skills. Its second commit edits alpha and removes beta.
SUITE="$T/suite"
mkdir -p "$SUITE/scripts" "$SUITE/skills/alpha" "$SUITE/skills/beta" "$SUITE/skills/gamma"
cp "$HERE/whats-new.sh" "$SUITE/scripts/whats-new.sh"
for s in alpha beta gamma; do printf '# %s\n' "$s" > "$SUITE/skills/$s/SKILL.md"; done
$git -C "$SUITE" init -q && $git -C "$SUITE" add -A && $git -C "$SUITE" commit -q -m "three skills"
OLD="$($git -C "$SUITE" rev-parse HEAD)"
printf '# alpha, edited\n' > "$SUITE/skills/alpha/SKILL.md"
$git -C "$SUITE" rm -q -r skills/beta && $git -C "$SUITE" add -A && $git -C "$SUITE" commit -q -m "edit alpha, remove beta"
NEW="$($git -C "$SUITE" rev-parse HEAD)"
WN="$SUITE/scripts/whats-new.sh"

# make_site <name> <skill>... — a site repo that bundles those skills as the suite had them
# at OLD, stamped at OLD. Prints the site folder.
make_site() {
  local name="$1" d s; shift
  d="$T/$name"; mkdir -p "$d/.claude/skills"
  for s in "$@"; do
    mkdir -p "$d/.claude/skills/$s"
    $git -C "$SUITE" show "$OLD:skills/$s/SKILL.md" > "$d/.claude/skills/$s/SKILL.md"
  done
  printf 'suite_commit: %s\ncopied: 2026-10-01\n' "$OLD" > "$d/.claude/skills/SUITE-VERSION"
  $git -C "$d" init -q && $git -C "$d" add -A && $git -C "$d" commit -q -m site
  printf '%s' "$d"
}
stamp() { sed -n 's/^suite_commit: //p' "$1/.claude/skills/SUITE-VERSION"; }

# --- 1. only a removed skill: the report names it and both ways out, and no refresh to run
S1="$(make_site gone beta)"
out="$(bash "$WN" "$S1" 2>&1)"; rc=$?
check "report: exit status 0"                                  test "$rc" -eq 0
check "report: a removed skill is marked removed upstream"      has "$out" "beta   (removed upstream"
check "report: names REFRESH-KEEP as the way to keep it"        has "$out" "REFRESH-KEEP"
check "report: says its files stay in the site, unmaintained"   has "$out" "unmaintained"
check "report: does not tell the reader to refresh"             lacks "$out" "Refresh them"
check "report: prints no --refresh command to run"              lacks "$out" "scripts/whats-new.sh --refresh"

# --- 2. --refresh on that site still stops, keeps the stamp, and names the way out
# stderr alone: the report above prints "list it in REFRESH-KEEP" too, which would pass for the error.
err="$(bash "$WN" --refresh "$S1" 2>&1 >/dev/null)"; rc=$?
check "refresh: stops with exit status 1"                       test "$rc" -eq 1
check "refresh: leaves the stamp where it was"                  test "$(stamp "$S1")" = "$OLD"
check "refresh: the error names REFRESH-KEEP as a way out"      has "$err" "REFRESH-KEEP, then re-run"

# --- 3. a removed skill and an updated one: both said, and a refresh for the rest
S3="$(make_site mixed alpha beta)"
out="$(bash "$WN" "$S3" 2>&1)"; rc=$?
check "mixed: exit status 0"                                    test "$rc" -eq 0
check "mixed: alpha is listed as an ordinary update"            has "$out" "  alpha"
check "mixed: beta is marked removed upstream"                  has "$out" "beta   (removed upstream"
check "mixed: refresh is offered for the rest"                  has "$out" "refresh the rest"
check "mixed: the --refresh command is printed"                 has "$out" "scripts/whats-new.sh --refresh"

# --- 4. only an updated skill: the report reads as it always did
S4="$(make_site updated alpha)"
out="$(bash "$WN" "$S4" 2>&1)"; rc=$?
check "updated: exit status 0"                                  test "$rc" -eq 0
check "updated: tells the reader to refresh"                    has "$out" "Refresh them"
check "updated: prints the --refresh command to run"            has "$out" "scripts/whats-new.sh --refresh"
check "updated: nothing is called removed"                      lacks "$out" "removed upstream"

# --- 4b. a removed skill beside an updated one the site pinned: each gets its own label
S4B="$(make_site both alpha beta)"
printf 'alpha\n' > "$S4B/.claude/skills/REFRESH-KEEP"
$git -C "$S4B" add -A && $git -C "$S4B" commit -q -m pin
out="$(bash "$WN" "$S4B" 2>&1)"
check "pinned + removed: alpha is marked pinned"                has "$out" "alpha   (pinned in REFRESH-KEEP"
check "pinned + removed: beta is marked removed upstream"       has "$out" "beta   (removed upstream"

# --- 5. a removed skill the site pinned: reported as pinned, and a refresh ends the repeat
S5="$(make_site pinned beta)"
printf 'beta # kept on purpose\n' > "$S5/.claude/skills/REFRESH-KEEP"
$git -C "$S5" add -A && $git -C "$S5" commit -q -m pin
out="$(bash "$WN" "$S5" 2>&1)"
check "pinned: marked as pinned"                                has "$out" "beta   (pinned in REFRESH-KEEP"
check "pinned: not marked removed"                              lacks "$out" "(removed upstream"
bash "$WN" --refresh "$S5" >/dev/null 2>&1; rc=$?
check "pinned: refresh exits 0"                                 test "$rc" -eq 0
check "pinned: refresh moves the stamp to the suite's head"     test "$(stamp "$S5")" = "$NEW"
out="$(bash "$WN" "$S5" 2>&1)"
check "pinned: the next report says up to date"                 has "$out" "Up to date"

# --- 6. a removed skill whose copy the site deleted: nothing to report
S6="$(make_site deleted beta gamma)"
rm -rf "$S6/.claude/skills/beta" && $git -C "$S6" add -A && $git -C "$S6" commit -q -m "delete the removed skill"
out="$(bash "$WN" "$S6" 2>&1)"
check "deleted: the next report says up to date"                has "$out" "Up to date"

# --- 7. an uncommitted deletion in the suite clone is not a removal: alpha is still in HEAD
rm -rf "$SUITE/skills/alpha"
out="$(bash "$WN" "$S4" 2>&1)"
check "uncommitted deletion: not called removed upstream"       lacks "$out" "removed upstream"
check "uncommitted deletion: still offered as an update"        has "$out" "Refresh them"
err="$(bash "$WN" --refresh "$S4" 2>&1 >/dev/null)"; rc=$?
check "uncommitted deletion: refresh refuses, as before"        test "$rc" -eq 1
check "uncommitted deletion: refresh says why it refuses"       has "$err" "uncommitted changes"
check "uncommitted deletion: refresh does not call it removed"  lacks "$err" "removed upstream"
check "uncommitted deletion: refresh leaves the stamp"          test "$(stamp "$S4")" = "$OLD"
$git -C "$SUITE" checkout -q -- skills/alpha

# --- 8. an untracked leftover folder for a removed skill is not the suite's skill: the report
# and --refresh agree it is removed, and --refresh does not copy it over the site's copy
S8="$(make_site leftover beta)"
mkdir -p "$SUITE/skills/beta" && printf '# a stray, never committed\n' > "$SUITE/skills/beta/SKILL.md"
out="$(bash "$WN" "$S8" 2>&1)"
check "leftover: the report calls it removed upstream"          has "$out" "beta   (removed upstream"
err="$(bash "$WN" --refresh "$S8" 2>&1 >/dev/null)"; rc=$?
check "leftover: refresh stops with exit status 1"              test "$rc" -eq 1
check "leftover: refresh says it was removed upstream"          has "$err" "was removed upstream"
check "leftover: refresh leaves the stamp"                      test "$(stamp "$S8")" = "$OLD"
check "leftover: the site's copy is not overwritten"            test "$(cat "$S8/.claude/skills/beta/SKILL.md")" = "# beta"
rm -rf "$SUITE/skills/beta"

# --- 8b. a file the suite clone holds but git does not track stays out of the site: the refresh
# copies the committed skill, the one the stamp names. One untracked, one ignored, and an
# assume-unchanged edit git status does not show. An export-ignore attribute must not thin it.
mkdir -p "$SUITE/.git/info" && printf 'cache.pyc\n' >> "$SUITE/.git/info/exclude"
printf 'SKILL.md export-ignore\n' >> "$SUITE/.git/info/attributes"
printf 'a stray note\n' > "$SUITE/skills/alpha/notes.md"
printf 'x\n' > "$SUITE/skills/alpha/cache.pyc"
$git -C "$SUITE" update-index --assume-unchanged skills/alpha/SKILL.md
printf '# a hidden edit\n' > "$SUITE/skills/alpha/SKILL.md"
S8B="$(make_site stray alpha)"
bash "$WN" --refresh "$S8B" >/dev/null 2>&1; rc=$?
check "untracked: refresh exits 0"                              test "$rc" -eq 0
check "untracked: the stamp moves to the suite's head"          test "$(stamp "$S8B")" = "$NEW"
check "untracked: alpha's SKILL.md is the committed one, not the hidden edit"     test "$(cat "$S8B/.claude/skills/alpha/SKILL.md")" = "# alpha, edited"
check "untracked: an untracked file stays behind"               test ! -e "$S8B/.claude/skills/alpha/notes.md"
check "untracked: an ignored file stays behind"                 test ! -e "$S8B/.claude/skills/alpha/cache.pyc"
rm -f "$SUITE/skills/alpha/notes.md" "$SUITE/skills/alpha/cache.pyc" "$SUITE/.git/info/attributes"
$git -C "$SUITE" update-index --no-assume-unchanged skills/alpha/SKILL.md
$git -C "$SUITE" checkout -q -- skills/alpha/SKILL.md

# --- 8c. a copy that fails (a git that refuses `checkout-index` stands in) stops the refresh, keeps the
# stamp and leaves the site's old copy as it was, with no half-built folder beside it.
mkdir -p "$T/noarchive"
printf '#!/bin/sh\n[ "$3" = checkout-index ] && { echo "fatal: no checkout-index" >&2; exit 128; }\nexec "%s" "$@"\n' "$(command -v git)" > "$T/noarchive/git"
chmod +x "$T/noarchive/git"
S8C="$(make_site nocopy alpha)"
err="$(PATH="$T/noarchive:$PATH" bash "$WN" --refresh "$S8C" 2>&1 >/dev/null)"; rc=$?
check "failed copy: refresh exits 1"                            test "$rc" -eq 1
check "failed copy: says it could not copy"                     has "$err" "could not copy alpha"
check "failed copy: leaves the stamp"                           test "$(stamp "$S8C")" = "$OLD"
check "failed copy: the site's old copy is intact"              test "$(cat "$S8C/.claude/skills/alpha/SKILL.md")" = "$($git -C "$SUITE" show "$OLD:skills/alpha/SKILL.md")"
check "failed copy: no half-built folder is left"               test ! -e "$S8C/.claude/skills/.alpha.refresh"
check "failed copy: no throwaway index is left"                 test ! -e "$S8C/.claude/skills/.alpha.refresh.index"

# --- 8d. an old copy that cannot be fully removed (a folder rm cannot empty stands in) stops the
# refresh before the new copy is moved: mv would nest it inside, and the stamp must not move.
S8D="$(make_site locked alpha)"
mkdir -p "$S8D/.claude/skills/alpha/locked" && printf 'x\n' > "$S8D/.claude/skills/alpha/locked/f"
$git -C "$S8D" add -A && $git -C "$S8D" commit -q -m locked
chmod 555 "$S8D/.claude/skills/alpha/locked"
err="$(bash "$WN" --refresh "$S8D" 2>&1 >/dev/null)"; rc=$?
chmod 755 "$S8D/.claude/skills/alpha/locked"
check "locked old copy: refresh exits 1"                        test "$rc" -eq 1
check "locked old copy: says it could not replace it"           has "$err" "could not replace the site's copy of alpha"
check "locked old copy: warns it may be partly removed"         has "$err" "may now be partly removed"
check "locked old copy: leaves the stamp"                       test "$(stamp "$S8D")" = "$OLD"
check "locked old copy: the new copy is not nested inside"      test ! -e "$S8D/.claude/skills/alpha/.alpha.refresh"

# --- 9. the two test folders stay behind on --refresh, and a change inside one alone
# is not an update. alpha's tests stand for a skill whose tests travel.
SB="$T/suite-bk" BK=skills/website-brand-kit
mkdir -p "$SB/scripts" "$SB/$BK/scripts/tests" "$SB/skills/alpha/scripts/tests"
cp "$HERE/whats-new.sh" "$SB/scripts/whats-new.sh"
printf '# brand kit\n' > "$SB/$BK/SKILL.md"
printf 'print(1)\n' > "$SB/$BK/scripts/brand_intake.py"
printf '# test 1\n' > "$SB/$BK/scripts/tests/test_x.py"
printf '# alpha\n' > "$SB/skills/alpha/SKILL.md"
printf '# test 1\n' > "$SB/skills/alpha/scripts/tests/test_a.py"
MO=skills/website-motion
mkdir -p "$SB/$MO/templates" "$SB/$MO/tests"
printf '# motion\n' > "$SB/$MO/SKILL.md"
printf '// spec\n' > "$SB/$MO/templates/motion.spec.ts"
printf '// test 1\n' > "$SB/$MO/tests/fixture.spec.ts"
$git -C "$SB" init -q && $git -C "$SB" add -A && $git -C "$SB" commit -q -m "three skills"
B0="$($git -C "$SB" rev-parse HEAD)"
# The site as the scaffold leaves it at B0: the two without their tests, alpha with them.
S9="$T/bk-site"; mkdir -p "$S9/.claude/skills"
cp -R "$SB/$BK" "$SB/skills/alpha" "$SB/$MO" "$S9/.claude/skills/"
rm -rf "$S9/.claude/$BK/scripts/tests" "$S9/.claude/$MO/tests"
printf 'suite_commit: %s\ncopied: 2026-10-01\n' "$B0" > "$S9/.claude/skills/SUITE-VERSION"
$git -C "$S9" init -q && $git -C "$S9" add -A && $git -C "$S9" commit -q -m site
printf '# brand kit, edited\n' > "$SB/$BK/SKILL.md"
printf '# test 2\n' > "$SB/$BK/scripts/tests/test_x.py"
printf '# test 2\n' > "$SB/skills/alpha/scripts/tests/test_a.py"
printf '# motion, edited\n' > "$SB/$MO/SKILL.md"
printf '// test 2\n' > "$SB/$MO/tests/fixture.spec.ts"
$git -C "$SB" add -A && $git -C "$SB" commit -q -m "edit all"
B1="$($git -C "$SB" rev-parse HEAD)"
bash "$SB/scripts/whats-new.sh" --refresh "$S9" >/dev/null 2>&1; rc=$?
check "brand kit refresh: exit status 0"                        test "$rc" -eq 0
check "brand kit refresh: the stamp moves to the suite's head"  test "$(stamp "$S9")" = "$B1"
check "brand kit refresh: its SKILL.md is the new one"          test "$(cat "$S9/.claude/$BK/SKILL.md")" = "# brand kit, edited"
check "brand kit refresh: its scripts arrive"                   test -f "$S9/.claude/$BK/scripts/brand_intake.py"
check "brand kit refresh: its scripts/tests stays behind"       test ! -e "$S9/.claude/$BK/scripts/tests"
check "motion refresh: its SKILL.md is the new one"             test "$(cat "$S9/.claude/$MO/SKILL.md")" = "# motion, edited"
check "motion refresh: its templates arrive"                    test -f "$S9/.claude/$MO/templates/motion.spec.ts"
check "motion refresh: its tests stay behind"                   test ! -e "$S9/.claude/$MO/tests"
check "brand kit refresh: alpha's tests still travel"           test "$(cat "$S9/.claude/skills/alpha/scripts/tests/test_a.py")" = "# test 2"
$git -C "$S9" add -A && $git -C "$S9" commit -q -m refreshed
printf '# test 3\n' > "$SB/$BK/scripts/tests/test_x.py"
$git -C "$SB" add -A && $git -C "$SB" commit -q -m "brand kit tests only"
out="$(bash "$SB/scripts/whats-new.sh" "$S9" 2>&1)"
check "brand kit tests only: the report says up to date"        has "$out" "Up to date"
printf '// test 3\n' > "$SB/$MO/tests/fixture.spec.ts"
$git -C "$SB" add -A && $git -C "$SB" commit -q -m "motion tests only"
out="$(bash "$SB/scripts/whats-new.sh" "$S9" 2>&1)"
check "motion tests only: the report says up to date"           has "$out" "Up to date"
# A pinned skill is compared from its own baseline, by a git call of its own.
S9P="$T/bk-pinned"; mkdir -p "$S9P/.claude/skills"
cp -R "$S9/.claude/$BK" "$S9/.claude/$MO" "$S9P/.claude/skills/"
printf 'website-brand-kit\nwebsite-motion\n' > "$S9P/.claude/skills/REFRESH-KEEP"
printf 'suite_commit: %s\ncopied: 2026-10-01\npinned: website-brand-kit %s\npinned: website-motion %s\n' \
  "$($git -C "$SB" rev-parse HEAD)" "$B1" "$B1" > "$S9P/.claude/skills/SUITE-VERSION"
out="$(bash "$SB/scripts/whats-new.sh" "$S9P" 2>&1)"
check "pinned, tests only: the report says up to date"          has "$out" "Up to date"
printf '# brand kit, edited again\n' > "$SB/$BK/SKILL.md"
$git -C "$SB" add -A && $git -C "$SB" commit -q -m "brand kit skill again"
out="$(bash "$SB/scripts/whats-new.sh" "$S9" 2>&1)"
check "brand kit edit: listed as an update"                     has "$out" "  website-brand-kit"
check "brand kit edit: lists the commit that changed it"        has "$out" "brand kit skill again"
check "brand kit edit: leaves out the tests-only commit"        lacks "$out" "brand kit tests only"
# A git that cannot read the exclude (stood in for by a wrapper that refuses it) must stop the
# report, not leave the list of changes empty and call the site up to date.
mkdir -p "$T/oldgit"
printf '#!/bin/sh\nfor a; do case "$a" in ":(exclude)"*) echo "fatal: Invalid pathspec magic" >&2; exit 128 ;; esac; done\nexec "%s" "$@"\n' "$(command -v git)" > "$T/oldgit/git"
chmod +x "$T/oldgit/git"
out="$(PATH="$T/oldgit:$PATH" bash "$SB/scripts/whats-new.sh" "$S9" 2>&1)"; rc=$?
check "git refusing the exclude: the report fails"              test "$rc" -ne 0
check "git refusing the exclude: says git could not list"       has "$out" "git could not list"
check "git refusing the exclude: never says up to date"         lacks "$out" "Up to date"

# A refresh whose removal of that folder fails (a wrapper that refuses just that path stands in)
# must stop before the stamp moves, not leave the folder in the refreshed skill and say nothing.
printf '# brand kit, edited a third time\n' > "$SB/$BK/SKILL.md"
$git -C "$SB" add -A && $git -C "$SB" commit -q -m "brand kit skill a third time"
B2="$($git -C "$SB" rev-parse HEAD)"
before="$(stamp "$S9")"
mkdir -p "$T/norm"
printf '#!/bin/sh\nfor a; do case "$a" in */scripts/tests) exit 1 ;; esac; done\nexec "%s" "$@"\n' "$(command -v rm)" > "$T/norm/rm"
chmod +x "$T/norm/rm"
out="$(PATH="$T/norm:$PATH" bash "$SB/scripts/whats-new.sh" --refresh "$S9" 2>&1)"; rc=$?
check "folder not removed: the refresh fails"                   test "$rc" -ne 0
check "folder not removed: says which folder is left"           has "$out" "/.claude/skills/website-brand-kit/scripts/tests from the refreshed website-brand-kit"
check "folder not removed: the stamp does not move"             test "$(stamp "$S9")" = "$before"
check "folder not removed: the folder is still there"           test -e "$S9/.claude/$BK/scripts/tests"
# What the message tells the owner to do: delete the folder, commit, run again.
rm -rf "$S9/.claude/$BK/scripts/tests" && $git -C "$S9" add -A && $git -C "$S9" commit -q -m "half refreshed"
out="$(bash "$SB/scripts/whats-new.sh" --refresh "$S9" 2>&1)"; rc=$?
check "folder not removed: running again as told finishes it"   test "$rc" -eq 0
check "folder not removed: that run moves the stamp"           test "$(stamp "$S9")" = "$B2"
check "folder not removed: that run leaves no scripts/tests"   test ! -e "$S9/.claude/$BK/scripts/tests"

# --- 10. new-website's copy step, run as SKILL.md writes it, on this checkout's skills through
# an install of links, as `make install` leaves one
KIT="$(CDPATH= cd -- "$HERE/../skills" && pwd)"
SCRIPT="$KIT/new-website/scripts/copy-skills.sh"
left_in() { sed -n "s/^LEFT_BEHIND='\(.*\)'\$/\1/p" "$1"; }
check "scaffold: whats-new.sh names the folders left behind"    test "$(left_in "$HERE/whats-new.sh")" = 'internal-link-audit/scripts/tests website-brand-kit/scripts/tests website-launch-check/scripts/tests website-motion/tests website-new-page/scripts/tests'
check "scaffold: copy-skills.sh holds the same line"            test "$(left_in "$SCRIPT")" = "$(left_in "$HERE/whats-new.sh")"
step="$(grep -F 'new-website/scripts/copy-skills.sh "$PROJECT_SKILLS_DIR"' "$KIT/new-website/SKILL.md")"
check "scaffold: SKILL.md holds the call, once"                 test "$(printf '%s\n' "$step" | grep -c copy-skills)" -eq 1
# The 29 the cp block of release 0.43 named, and the four optional ones.
ALWAYS_043='website-positioning website-positioning-check website-content-guide website-seo-geo
website-design-system website-testimonials website-qa website-review ai-seo schema-markup
seo-audit site-architecture customer-research copywriting image outgoing-link-audit
internal-link-audit og-images website-permissions search-console-setup business-listings-setup
website-motion website-story website-scorecard website-brand-kit website-tagline
website-new-page website-launch-check website-team-setup'
OPTIONAL_043='keystatic-setup astro-i18n-setup website-contact-form website-hero-carousel'
# install <name> <skill to leave out, or -> — a folder of links to every skill. Prints it.
install() {
  local d="$T/$1" s; mkdir -p "$d"
  for s in "$KIT"/*/; do s="${s%/}"; [ "${s##*/}" = "$2" ] || ln -s "$s" "$d/${s##*/}"; done
  printf '%s' "$d"
}
# copy_step <install> <destination> [optional skill…] — SKILL.md's line with names added at its end.
copy_step() { local root="$1" dest="$2"; shift 2; SKILLS_ROOT="$root" PROJECT_SKILLS_DIR="$dest" bash -c "set -e; $step $*"; }
# not_arrived <skills folder> <skill…> — the names that are not a real folder with a SKILL.md there.
not_arrived() { local d="$1" s; shift; for s in "$@"; do [ -d "$d/$s" ] && [ ! -L "$d/$s" ] && [ -f "$d/$s/SKILL.md" ] || printf '%s ' "$s"; done; }
LINKS="$(install links -)"
PSD="$T/scaffold/.claude/skills"
copy_step "$LINKS" "$PSD" >"$T/scaffold.log" 2>&1; rc=$?
check "scaffold: the copy step exits 0"                         test "$rc" -eq 0
check "scaffold: every skill of 0.43's block arrives"           test -z "$(not_arrived "$PSD" $ALWAYS_043)"
check "scaffold: no optional skill that was not asked for"      test ! -e "$PSD/keystatic-setup"
check "scaffold: no link in the site"                           test -z "$(find "$PSD" -type l)"
check "scaffold: no temporary folder is left"                   test -z "$(find "$PSD" -maxdepth 1 -name '.copy.*')"
differs="$(for s in $ALWAYS_043; do diff -rq "$KIT/$s" "$PSD/$s"; done 2>&1)"
check "scaffold: only the toolkit's test folders are missing"   test "$differs" = "Only in $KIT/internal-link-audit/scripts: tests
Only in $KIT/website-motion: tests
Only in $KIT/website-brand-kit/scripts: tests
Only in $KIT/website-new-page/scripts: tests
Only in $KIT/website-launch-check/scripts: tests"
check "scaffold: the brand kit's scripts arrive"                test -f "$PSD/website-brand-kit/scripts/brand_intake.py"
FULL="$T/full site/.claude/skills"
copy_step "$LINKS" "$FULL" $OPTIONAL_043 >"$T/full.log" 2>&1; rc=$?
check "scaffold: with the optional skills, exits 0"             test "$rc" -eq 0
check "scaffold: they all arrive, into a path with a space"     test -z "$(not_arrived "$FULL" $ALWAYS_043 $OPTIONAL_043)"
# Without website-qa in the install the step fails and names it; put back, a second run adds it
# and leaves an edited copy alone.
NOQA="$(install noqa website-qa)"; QA="$T/qa/.claude/skills"
out="$(copy_step "$NOQA" "$QA" 2>&1)"; rc=$?
check "missing skill: the step exits 1"                         test "$rc" -eq 1
check "missing skill: names it"                                 has "$out" "website-qa (not copied from"
check "missing skill: not in the site"                          test ! -e "$QA/website-qa"
printf '# the owner edited this\n' > "$QA/copywriting/SKILL.md"
ln -s "$KIT/website-qa" "$NOQA/website-qa"
out="$(copy_step "$NOQA" "$QA" 2>&1)"; rc=$?
check "second run: exits 0"                                     test "$rc" -eq 0
check "second run: adds the missing skill"                      test -z "$(not_arrived "$QA" $ALWAYS_043)"
check "second run: says what it kept"                           has "$out" "kept copywriting: it is already there"
check "second run: the edited SKILL.md stays"                   test "$(cat "$QA/copywriting/SKILL.md")" = "# the owner edited this"
# A link in the destination, or a folder with no SKILL.md, is not a skill in the site.
LK="$T/linked/.claude/skills"; mkdir -p "$LK/copywriting"; ln -s "$KIT/website-qa" "$LK/website-qa"
out="$(copy_step "$LINKS" "$LK" 2>&1)"; rc=$?
check "bad destination: exits 1"                                test "$rc" -eq 1
check "bad destination: names the link"                         has "$out" "website-qa (a link, not a folder)"
check "bad destination: names the folder without SKILL.md"      has "$out" "copywriting (there, but without SKILL.md)"
# A link nobody asked for is one too: the site's repository would point into this computer.
OL="$T/otherlink/.claude/skills"; mkdir -p "$OL"; ln -s "$KIT/website-qa" "$OL/my-own"; ln -s nowhere "$OL/.hidden"
out="$(copy_step "$LINKS" "$OL" 2>&1)"; rc=$?
check "other link: exits 1"                                     test "$rc" -eq 1
check "other link: names it"                                    has "$out" "my-own (a link, not a folder)"
check "other link: names a hidden one too"                      has "$out" ".hidden (a link, not a folder)"
TD="$T/dotdot/.claude/skills"; mkdir -p "$TD"; ln -s nowhere "$TD/..notes"
out="$(copy_step "$LINKS" "$TD" 2>&1)"; rc=$?
check "two-dot link: exits 1"                                   test "$rc" -eq 1
check "two-dot link: names it"                                  has "$out" "..notes (a link, not a folder)"
LF="$T/linkfolder/.claude"; mkdir -p "$LF" "$T/elsewhere"; ln -s "$T/elsewhere" "$LF/skills"
out="$(copy_step "$LINKS" "$LF/skills" 2>&1)"; rc=$?
check "linked skills folder: exits 1"                           test "$rc" -eq 1
check "linked skills folder: says so"                           has "$out" "is a link, not a folder: nothing copied"
check "linked skills folder: nothing is written through it"     test -z "$(ls -A "$T/elsewhere")"
out="$(copy_step "$LINKS" "$LF/skills/" 2>&1)"; rc=$?
check "folder with a slash at the end: refused"                 test "$rc" -eq 2
check "folder with a slash at the end: nothing is written"      test -z "$(ls -A "$T/elsewhere")"
# Other spellings and places of a link that would take the skills out of the site.
out="$(copy_step "$LINKS" "$LF/skills/." 2>&1)"; rc=$?
check "linked folder as skills/.: exits 1"                      test "$rc" -eq 1
check "linked folder as skills/.: nothing is written"           test -z "$(ls -A "$T/elsewhere")"
mkdir -p "$T/linkparent" "$T/elsewhere2"; ln -s "$T/elsewhere2" "$T/linkparent/.claude"
for spelled in "$T/linkparent/.claude/skills" "$T/linkparent/.claude/./skills"; do
  out="$(copy_step "$LINKS" "$spelled" 2>&1)"; rc=$?
  check "linked .claude, ${spelled#"$T/linkparent/"}: exits 1"       test "$rc" -eq 1
  check "linked .claude, ${spelled#"$T/linkparent/"}: says so"       has "$out" "is reached through a link"
  check "linked .claude, ${spelled#"$T/linkparent/"}: nothing is written through it" test -z "$(ls -A "$T/elsewhere2")"
done
out="$(cd "$T/linkparent/.claude" && copy_step "$LINKS" skills 2>&1)"; rc=$?
check "linked .claude, from inside it: exits 1"                 test "$rc" -eq 1
check "linked .claude, from inside it: nothing is written"      test -z "$(ls -A "$T/elsewhere2")"
IN="$T/inside/.claude/skills"; mkdir -p "$IN/copywriting/more"; printf '# c\n' > "$IN/copywriting/SKILL.md"
ln -s "$KIT/website-qa" "$IN/copywriting/more/qa"
out="$(copy_step "$LINKS" "$IN" 2>&1)"; rc=$?
check "link inside a kept skill: exits 1"                       test "$rc" -eq 1
check "link inside a kept skill: names the skill"               has "$out" "copywriting (there, with a link inside"
# A link higher up is no reason to stop (/tmp on a Mac). Run as new-website runs it: from the
# site's folder, with the skills folder named from there.
mkdir -p "$T/realhome/site"; ln -s "$T/realhome" "$T/homelink"
out="$(cd "$T/homelink/site" && copy_step "$LINKS" .claude/skills 2>&1)"; rc=$?
check "link above the site: exits 0"                            test "$rc" -eq 0
check "link above the site: the skills arrive"                  test -f "$T/realhome/site/.claude/skills/website-qa/SKILL.md"
out="$(cd "$T/homelink/site" && copy_step "$LINKS" .claude/./skills/. 2>&1)"; rc=$?
check "an unlinked path spelled with dots: exits 0"             test "$rc" -eq 0
# A copy that stops half-way (a link to nothing inside the skill) leaves no half-copied skill, so a
# later run does not keep half of one.
HALF="$(install half website-qa)"; mkdir "$HALF/website-qa"; printf '# qa\n' > "$HALF/website-qa/SKILL.md"
ln -s "$T/nowhere" "$HALF/website-qa/zz-broken"
H="$T/halfway/.claude/skills"
out="$(copy_step "$HALF" "$H" 2>&1)"; rc=$?
check "half a copy: exits 1"                                    test "$rc" -eq 1
check "half a copy: names the skill"                            has "$out" "website-qa (not copied from"
check "half a copy: no skill folder in the site"                test ! -e "$H/website-qa"
check "half a copy: no temporary folder is left"                test -z "$(find "$H" -maxdepth 1 -name '.copy.*')"
# An optional name typed wrong, or two quoted as one, stops before anything is copied.
for bad in keystatic "'keystatic-setup astro-i18n-setup'"; do
  out="$(copy_step "$LINKS" "$T/wrong" "$bad" 2>&1)"; rc=$?
  check "wrong name $bad: exits 2"                              test "$rc" -eq 2
  check "wrong name $bad: names the four"                       has "$out" "these are: $OPTIONAL_043"
  check "wrong name $bad: copies nothing"                       test ! -e "$T/wrong"
done
# No .md file a site's assistant reads names the test files it does not get.
check "scaffold: website-motion's .md files name no test file"  test -z "$(grep -rlE 'fixture\.spec\.ts|motion-fixture' --include='*.md' "$PSD/website-motion")"
# finds_none <out> <grep args>: true only when grep finds nothing (exit 1). A match (0) and an
# error (2: a folder it could not read) are both false; what grep printed is kept in <out>.
finds_none() { local out="$1"; shift; grep "$@" > "$out" 2>&1; [ "$?" -eq 1 ]; }
fails() { ! "$@"; }
# test_modules <dir>: the name of every *.py under <dir>, in subfolders too, joined by "|". Fails,
# printing nothing, when find could not read all of <dir>: a partial list would let imports pass.
test_modules() {
  local files; files="$(find "$1" -name '*.py')" || return 1
  printf '%s\n' "$files" | sed 's#.*/##; s/\.py$//' | sort -u | paste -sd'|' -
}
check "scaffold: a folder grep cannot read is not called clean" fails finds_none "$T/none" -rl x "$T/no-such-folder"
mkdir -p "$T/mods/sub" && : > "$T/mods/a.py" && : > "$T/mods/sub/b.py" && : > "$T/mods/sub/c.txt"
check "scaffold: a module in a subfolder is named too"           test "$(test_modules "$T/mods")" = "a|b"
check "scaffold: a folder find cannot read gives no names"      fails test_modules "$T/no-such-folder"
# A scripts/tests folder can stay behind only while nothing a site's assistant reads asks to run it.
# The code check is a tripwire for the usual ways, read and not run: it catches a line that starts
# with `import` or `from`, or calls `require(`, and names the tests package or one of its modules
# (names from the toolkit's own folder); `scripts/tests` anywhere; and a `tests` path segment right
# after a quote, a slash or a dot. It lets through a quoted "tests" in brackets or before a colon (a
# key, as `_install.py` uses one), and `tests/…` after a space (how the scripts' comments name test
# files). It does NOT catch every way: an import continued on the next line, or a ["tests"] list
# joined into a path later, passes. When in doubt it fails, so a false alarm costs a rewording.
W='[^A-Za-z0-9_]'
for sk in internal-link-audit website-brand-kit website-launch-check website-new-page; do
  check "scaffold: $sk's tests do not arrive"                    test ! -e "$PSD/$sk/scripts/tests"
  check "scaffold: no $sk instruction runs its tests"            finds_none "$T/runs" -rlE 'scripts/tests|unittest|pytest' --include='*.md' "$PSD/$sk"
  [ ! -s "$T/runs" ] || sed 's/^/     /' "$T/runs"
  mods="$(test_modules "$HERE/../skills/$sk/scripts/tests")" || mods=""
  check "scaffold: the toolkit's $sk tests are found"            test -n "$mods"
  case "$mods" in *[!A-Za-z0-9_\|]*) mods=" a module name that is not a plain name: $mods" ;; esac
  check "scaffold: $sk's test module names are plain names"      lacks "$mods" " a module name that is not"
  PAT="^[[:space:]]*(from|import)$W([^#]*$W)?(tests|$mods)($W|\$)|require[[:space:]]*\\(.*$W(tests|$mods)($W|\$)|scripts/tests|[\"'/.]tests([/.]|[\"']([^]:]|\$))"
  # Other skills' .md files name the starter's own tests/ folder, so only brand kit's are read here.
  md=(); [ "$sk" = website-brand-kit ] || md=(--exclude='*.md')
  check "scaffold: no $sk file reaches for its tests"            finds_none "$T/reach" -rnE ${md[@]+"${md[@]}"} "$PAT" "$PSD/$sk"
  [ ! -s "$T/reach" ] || sed 's/^/     /' "$T/reach"
done

# --- 11. a pinned skill's upstream changes outlive a refresh. The stamp moves on for the other
# skills, while the pinned one keeps its own baseline until the owner deletes its pinned: line;
# before, the next report said "Up to date" over the pinned fork's drift. Enters as an owner
# does, through make refresh and make whats-new.
mk() { make -s --no-print-directory -C "$SUITE" -f "$HERE/../Makefile" "$@" 2>&1; }
S11="$(make_site pinned-drift alpha gamma)"
printf 'alpha # a local fork\n' > "$S11/.claude/skills/REFRESH-KEEP"
$git -C "$S11" add -A && $git -C "$S11" commit -q -m pin
out="$(mk refresh PROJECT="$S11")"; rc=$?
check "pinned drift: refresh exits 0"                           test "$rc" -eq 0
check "pinned drift: the stamp moves to the suite's head"       test "$(stamp "$S11")" = "$NEW"
check "pinned drift: the pinned copy is left as it was"         test "$(cat "$S11/.claude/skills/alpha/SKILL.md")" = "# alpha"
check "pinned drift: the stamp keeps alpha's old baseline"      grep -qxF "pinned: alpha $OLD" "$S11/.claude/skills/SUITE-VERSION"
$git -C "$S11" add -A && $git -C "$S11" commit -q -m refreshed
out="$(mk whats-new PROJECT="$S11")"
check "pinned drift: the next report still lists alpha"         has "$out" "alpha   (pinned in REFRESH-KEEP"
check "pinned drift: with the change it skipped"                has "$out" "edit alpha, remove beta"
check "pinned drift: the next report is not up to date"         lacks "$out" "Up to date"
check "pinned drift: the report says how to end it"             has "$out" "delete its \`pinned:\` line"
printf '# alpha, edited again\n' > "$SUITE/skills/alpha/SKILL.md"
$git -C "$SUITE" add -A && $git -C "$SUITE" commit -q -m "edit alpha again"
mk refresh PROJECT="$S11" >/dev/null; rc=$?
check "pinned drift: a second refresh exits 0"                  test "$rc" -eq 0
check "pinned drift: it keeps the first baseline"               grep -qxF "pinned: alpha $OLD" "$S11/.claude/skills/SUITE-VERSION"
$git -C "$S11" add -A && $git -C "$S11" commit -q -m refreshed
out="$(mk whats-new PROJECT="$S11")"
check "pinned drift: both skipped changes are listed"           has "$out" "edit alpha again"
check "pinned drift: the first one too"                         has "$out" "edit alpha, remove beta"
grep -v '^pinned: ' "$S11/.claude/skills/SUITE-VERSION" > "$T/sv" && mv "$T/sv" "$S11/.claude/skills/SUITE-VERSION"
out="$(mk whats-new PROJECT="$S11")"
check "pinned drift: without the line, up to date"              has "$out" "Up to date"
printf 'pinned: alpha 0123456789abcdef0123456789abcdef01234567\n' >> "$S11/.claude/skills/SUITE-VERSION"
out="$(mk whats-new PROJECT="$S11")"; rc=$?
check "pinned drift: a baseline not in the clone fails"         test "$rc" -ne 0
check "pinned drift: and says which line"                       has "$out" "the pinned baseline of alpha"
grep -v '^pinned: ' "$S11/.claude/skills/SUITE-VERSION" > "$T/sv" && mv "$T/sv" "$S11/.claude/skills/SUITE-VERSION"
printf 'pinned: alpha\n' >> "$S11/.claude/skills/SUITE-VERSION"
out="$(mk whats-new PROJECT="$S11")"; rc=$?
check "pinned drift: a line with no commit fails"               test "$rc" -ne 0
check "pinned drift: and says the line names no commit"         has "$out" "the line 'pinned: alpha' in"
check "pinned drift: ... names no commit"                        has "$out" "names no commit"
# --stamp, the scaffold's call and an owner's reset, keeps the pinned lines: dropping one would
# end the report of that fork's skipped changes with nobody deleting it.
grep -v '^pinned: ' "$S11/.claude/skills/SUITE-VERSION" > "$T/sv" && mv "$T/sv" "$S11/.claude/skills/SUITE-VERSION"
printf 'pinned: alpha %s\n' "$OLD" >> "$S11/.claude/skills/SUITE-VERSION"
bash "$WN" --stamp "$S11/.claude/skills/" >/dev/null 2>&1; rc=$?
check "pinned drift: --stamp exits 0"                           test "$rc" -eq 0
check "pinned drift: --stamp moves the stamp"                   test "$(stamp "$S11")" = "$($git -C "$SUITE" rev-parse HEAD)"
check "pinned drift: --stamp keeps the pinned line"             grep -qxF "pinned: alpha $OLD" "$S11/.claude/skills/SUITE-VERSION"

if [ "$fails" -ne 0 ]; then echo "test_whats_new_removed_skill: $fails case(s) failed"; exit 1; fi
echo "test_whats_new_removed_skill: all cases passed"
