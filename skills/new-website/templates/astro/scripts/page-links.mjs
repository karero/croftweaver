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

// By default the parser skips <pre> and drops unclosed tags, links and all; only script and style stay unread.
const OPTIONS = { blockTextElements: { script: false, style: false }, parseNoneClosedTags: true };

// As a browser reads an address: no tab or line break, no space or control character at the ends,
// the scheme in any case.
function clean(href) {
  return href
    .replace(/[\t\n\r]/g, '')
    .replace(/^[\x00-\x20]+|[\x00-\x20]+$/g, '')
    .replace(/^https?:/i, (scheme) => scheme.toLowerCase());
}

// Inline SVG may self-close these two; the parser would take what follows, links and all, as their text.
const SELF_CLOSED = /<(?:style|script)\b[^<>]*\/>/gi;

const out = [];
for (const file of readFileSync(0, 'utf8').split('\n').filter(Boolean)) {
  for (const a of parse(readFileSync(file, 'utf8').replace(SELF_CLOSED, ''), OPTIONS).querySelectorAll('a')) {
    const href = a.getAttribute('href') ?? a.getAttribute('xlink:href');
    if (href !== undefined) out.push(`${file}\t${clean(href)}\n`);
  }
}
process.stdout.write(out.join(''));
