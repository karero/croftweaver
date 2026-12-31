// The <a> links of built pages, for check_internal_links.sh and check_external_links.sh.
// Run: find dist -name '*.html' | node scripts/page-links.mjs   (prints "file<TAB>href" per link)

import { readFileSync } from 'node:fs';

let parse;
try {
  ({ parse } = await import('node-html-parser'));
} catch (e) {
  console.error(`✗ node-html-parser cannot be loaded (${e.code ?? e.message}), so no link can be read.`);
  console.error('  Run npm install, or, if package.json does not name it, npm install node-html-parser.');
  process.exit(1);
}

// By default the parser skips <pre> and drops unclosed tags, links and all. Script and style are kept
// as unread text.
const OPTIONS = { blockTextElements: { script: true, style: true }, parseNoneClosedTags: true };

// As a browser reads an address: no tab or line break, no space or control character at the ends,
// the scheme in any case.
function clean(href) {
  return href
    .replace(/[\t\n\r]/g, '')
    .replace(/^[\x00-\x20]+|[\x00-\x20]+$/g, '')
    .replace(/^https?:/i, (scheme) => scheme.toLowerCase());
}

// Inline SVG may self-close <style/> and <script/>, but the parser takes what follows as their
// text, links and all: such text is read again.
function anchors(html) {
  const root = parse(html, OPTIONS);
  const found = root.querySelectorAll('a');
  for (const el of root.querySelectorAll('script, style')) {
    const tag = html.slice(el.range[0] + 1 + el.rawTagName.length);
    const afterAttributes = tag.slice(tag.indexOf(el.rawAttrs) + el.rawAttrs.length);
    if (afterAttributes.trimStart().startsWith('/>')) found.push(...anchors(el.rawText));
  }
  return found;
}

const out = [];
for (const file of readFileSync(0, 'utf8').split('\n').filter(Boolean)) {
  for (const a of anchors(readFileSync(file, 'utf8'))) {
    const href = a.getAttribute('href') ?? a.getAttribute('xlink:href');
    if (href !== undefined) out.push(`${file}\t${clean(href)}\n`);
  }
}
process.stdout.write(out.join(''));
