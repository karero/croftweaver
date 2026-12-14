// Runs svgo's default preset on SVGs whose <style> uses many selector forms; prints one output per case.
const dir = process.argv[2];
const { optimize } = await import(dir + "/node_modules/svgo/lib/svgo-node.js");
const sels = [".a", "#i", "rect", "g > rect", "g rect", "rect + circle", "rect ~ circle", "[fill]", "[fill=blue]",
  "[data-x|=es]", "[data-x^=e]", "[data-x$=s]", "[data-x*=s]", "[class~=a]", "rect:first-child", "circle:last-child",
  "rect:nth-child(2n+1)", "circle:not(.a)", ":is(rect,circle)", "g:has(> rect)", "svg|rect", "*", ".a.b", "[xml\\:lang|=es]",
  "rect:first-of-type", "circle:nth-last-child(1)", ".a,.b", "g>circle.b", "[DATA-X=es i]", ":root rect"];
const out = {};
for (const s of sels) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20"><style>${s}{fill:red}</style><g class="a" id="i"><rect class="a" data-x="es" fill="blue" width="5" height="5"/><circle class="b" cx="9" cy="9" r="3"/></g></svg>`;
  try { out[s] = optimize(svg, { plugins: ["preset-default"] }).data; } catch (e) { out[s] = "ERROR " + e.message; }
}
console.log(JSON.stringify(out, null, 1));
