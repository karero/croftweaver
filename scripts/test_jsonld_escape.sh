#!/usr/bin/env bash
#
# test_jsonld_escape.sh — builds a copy of the starter with a page whose schema text holds a
# closing script tag, through src/layouts/Base.astro, and reads the built page in a browser.
#
# Why it exists: the layout writes each JSON-LD block with set:html, which Astro does not escape.
# Unescaped, such text ends the block and the rest of it becomes a script of its own.
#
# Needs the template's packages (`npm ci` in skills/new-website/templates/astro), node and
# Playwright's Chromium.
#
# Usage: bash scripts/test_jsonld_escape.sh
set -u
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SITE="$HERE/../skills/new-website/templates/astro"
[ -x "$SITE/node_modules/.bin/astro" ] || { echo "FAIL — no astro: run npm ci in skills/new-website/templates/astro first."; exit 1; }
T="$(mktemp -d "${TMPDIR:-/tmp}/jsonld-escape-test.XXXXXX")" \
  || { echo "FAIL — could not create a temp dir."; exit 1; }
trap 'rm -rf "$T"' EXIT

# A copy of the site; its packages come from the template through a link.
cp -R "$SITE/src" "$SITE/public" "$SITE/astro.config.mjs" "$SITE/tsconfig.json" "$SITE/package.json" "$T/" \
  && ln -s "$SITE/node_modules" "$T/node_modules" \
  || { echo "FAIL — could not copy the starter."; exit 1; }

# "plain" says how many scripts a page of this layout has. Each other page holds one hostile
# text, so that neither can hide what the other does.
cat >"$T/src/probe.json" <<'EOF'
{
  "plain": { "name": "a name", "description": "a description" },
  "name": { "name": "x</script><script>window.hit=1</script>", "description": "a description" },
  "description": { "name": "a name", "description": "a </SCRIPT ><script>window.hit=1</script> b <!--<script> c & d" }
}
EOF
for page in plain name description; do
  cat >"$T/src/pages/probe-$page.astro" <<EOF
---
import Base from '../layouts/Base.astro';
import probe from '../probe.json';
const { name, description } = probe['${page}'];
---
<Base title="Probe" description={description} schemas={[{ '@context': 'https://schema.org', '@type': 'Thing', name }]}>
  <h1>Probe</h1>
</Base>
EOF
done

cat >"$T/check.mjs" <<'EOF'
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { chromium } from '@playwright/test';

const probe = JSON.parse(readFileSync('src/probe.json', 'utf8'));
const browser = await chromium.launch();
let failed = 0;
const check = (ok, what) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
  if (!ok) failed++;
};
async function read(name) {
  const page = await browser.newPage();
  await page.goto(pathToFileURL(`dist/probe-${name}.html`).href);
  return page.evaluate(() => ({
    scripts: document.scripts.length,
    hit: window.hit,
    blocks: [...document.querySelectorAll('script[type="application/ld+json"]')].map((s) => s.textContent),
  }));
}
try {
  const plain = await read('plain');
  check(plain.blocks.length > 1, `a plain page has more than one JSON-LD block (${plain.blocks.length})`);
  for (const which of ['name', 'description']) {
    const got = await read(which);
    const at = `hostile ${which}:`;
    check(got.scripts === plain.scripts, `${at} no extra or missing script element (${got.scripts}, a plain page has ${plain.scripts})`);
    check(got.hit === undefined, `${at} nothing from the text ran`);
    const nodes = [];
    for (const block of got.blocks) {
      try {
        nodes.push(JSON.parse(block));
      } catch {
        check(false, `${at} a block does not parse: ${block.slice(0, 80)}`);
      }
    }
    const type = which === 'name' ? 'Thing' : 'WebPage';
    check(nodes.find((n) => n['@type'] === type)?.[which] === probe[which][which], `${at} the text comes back as it was written`);
  }
} finally {
  await browser.close();
}
process.exit(failed ? 1 : 0);
EOF

(cd "$T" && node_modules/.bin/astro build >build.log 2>&1) \
  || { echo "FAIL — the copy did not build:"; tail -n 30 "$T/build.log"; exit 1; }
(cd "$T" && node check.mjs) || { echo "test_jsonld_escape: FAILED"; exit 1; }
echo "test_jsonld_escape: all checks passed"
