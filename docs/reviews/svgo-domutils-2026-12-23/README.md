# svgo with css-select 7 (domutils 4.1.2): output compared, 2026-12-23

The starter's `overrides` block moves `svgo`'s `css-select` from 6.0.0 to 7.0.0, which brings
`domutils` 4.1.2 instead of 3.2.2 (six advisories on 3.x, two high and four moderate, first fixed in 4.1.0). Two installs
were compared on Node 26.15.1 with `svgo` 4.1.0: origin/main's lockfile (before) and this
branch's (after), each by `npm ci` in its own copy of the starter.

1. `run-svgo.mjs <install> <svg folder> <out>` runs each install's own `svgo` on 85 SVGs under
   three configs (the default preset; multipass with `inlineStyles` on every match; and
   `removeAttributesBySelector`), 255 outputs. The SVGs: the three in `svg/` (selector forms,
   `<style>` in `<defs>`, 300 nested groups), 8 shipped inside the starter's `node_modules`, and
   74 from the maintainer's own sites and apps (not committed). `diff -r` of the two output
   folders: no difference, and no run threw.
2. The starter with `experimental: { svgOptimizer: svgoOptimizer() }` and one page importing the
   85 SVGs as components, built with `npx astro build` in each install: the page's HTML is
   byte-identical, and every file in `dist/` has the same content (two assets with the same
   content take either file's name, by build order).
3. `../svgo-css-what-2026-12-14/compare.mjs` (30 selector forms): identical in both installs,
   and identical to that folder's `output.json`.

`css-select` 7's `Adapter` interface, which `svgo` implements, matches 6.0.0's apart from
parameter names, and it still exports `is`, `selectAll` and `selectOne`, which `svgo` imports.
