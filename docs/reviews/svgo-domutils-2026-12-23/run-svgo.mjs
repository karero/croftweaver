// Runs the copy's own svgo on every SVG in a folder under three configs and writes each output, to diff two installs.
import { readdirSync, readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
const [copy, corpus, out] = process.argv.slice(2);
const { optimize } = await import(pathToFileURL(join(copy, 'node_modules/svgo/lib/svgo.js')));
const configs = {
  default: {},
  multipass_inline_all: { multipass: true, plugins: [{ name: 'preset-default', params: { overrides: { inlineStyles: { onlyMatchedOnce: false, removeMatchedSelectors: true } } } }] },
  by_selector: { plugins: ['preset-default', { name: 'removeAttributesBySelector', params: { selectors: [
    { selector: 'rect:not(.c)', attributes: 'fill' }, { selector: 'g > path:nth-child(2n)', attributes: 'd' },
    { selector: '[data-x="1"], circle:last-child', attributes: ['cx', 'width'] }, { selector: 'svg > g:first-of-type *', attributes: 'class' } ] } }] },
};
let n = 0;
for (const [name, cfg] of Object.entries(configs)) {
  mkdirSync(join(out, name), { recursive: true });
  for (const f of readdirSync(corpus).sort()) {
    const src = readFileSync(join(corpus, f), 'utf8');
    let res; const t = performance.now();
    try { res = optimize(src, { ...cfg, path: f }).data; } catch (e) { res = 'ERROR: ' + e.message; }
    writeFileSync(join(out, name, f), res); n++;
    const ms = performance.now() - t; if (ms > 200) console.log('slow', name, f, ms.toFixed(0), 'ms');
  }
}
console.log('optimised', n);
