// Runs the website-motion template (templates/motion.spec.ts) and fixture.spec.ts against a
// page built from the code blocks of SKILL.md §2, then deletes one line of the snippet at a
// time and checks the spec that guards that line goes red. Needs an install of the starter
// (npm ci in skills/new-website/templates/astro) to borrow @playwright/test from, and a
// Chromium (npx playwright install chromium). MOTION_NODE_MODULES=<node_modules> picks
// another install; without one these tests skip, and with MOTION_FIXTURE_REQUIRED=1 they fail.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const skillDir = resolve(here, '..');
const nodeModules = process.env.MOTION_NODE_MODULES
  || resolve(skillDir, '..', 'new-website', 'templates', 'astro', 'node_modules');
const haveInstall = existsSync(join(nodeModules, '@playwright', 'test', 'cli.js'));
const skip = haveInstall ? false : `no @playwright/test in ${nodeModules}`;
if (skip && process.env.MOTION_FIXTURE_REQUIRED === '1') {
  throw new Error(`MOTION_FIXTURE_REQUIRED=1 and ${skip}`);
}

// §2's own blocks: the first css and the first js after its heading.
const skill = readFileSync(join(skillDir, 'SKILL.md'), 'utf8');
const section = skill.slice(skill.indexOf('\n## 2. '), skill.indexOf('\n## 3. '));
const block = (lang) => {
  const m = section.match(new RegExp('```' + lang + '\\n([\\s\\S]*?)\\n```'));
  assert.ok(m, `SKILL.md §2 has no ${lang} block`);
  return m[1];
};
const CSS = block('css');
const JS = block('js');

function page(js) {
  const sections = [1, 2, 3, 4, 5, 6].map((n) =>
    `<section id="s${n}"><p class="eyebrow">Label ${n}</p><h2 class="section-title">Heading ${n}</h2>` +
    `<p class="section-subtitle">Subtitle ${n}</p><div class="filler"></div></section>`).join('\n');
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><title>fixture</title>
<style>
body { margin: 0; font: 16px/1.4 sans-serif; }
.hero { height: 100vh; } .filler { height: 500px; }
html { scroll-behavior: smooth; }
${CSS}
@media (prefers-reduced-motion: reduce) { html { scroll-behavior: auto; } }
</style></head><body>
<header class="hero"><h1>Hero</h1></header>
${sections}
<script>${js}</script></body></html>`;
}

async function serve(js) {
  const server = createServer((req, res) => {
    const path = req.url.split(/[?#]/)[0];
    if (path !== '/' && path !== '/blank.html') { res.writeHead(404).end(); return; }
    res.writeHead(200, { 'content-type': 'text/html' });
    res.end(path === '/' ? page(js) : '<!doctype html><title>blank</title><p>blank</p>');
  });
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  return server;
}

// One Playwright run of both spec files; returns each test's title and status.
async function run(js, editSpec = (text) => text) {
  const server = await serve(js);
  const work = mkdtempSync(join(tmpdir(), 'motion-fixture-'));
  try {
    mkdirSync(join(work, 'tests'));
    const spec = readFileSync(join(skillDir, 'templates', 'motion.spec.ts'), 'utf8');
    writeFileSync(join(work, 'tests', 'motion.spec.ts'), editSpec(spec));
    cpSync(join(here, 'fixture.spec.ts'), join(work, 'tests', 'fixture.spec.ts'));
    symlinkSync(nodeModules, join(work, 'node_modules'));
    writeFileSync(join(work, 'playwright.config.ts'),
      `import { defineConfig } from '@playwright/test';
export default defineConfig({ testDir: './tests', workers: 1, retries: 0,
  use: { baseURL: process.env.MOTION_BASE_URL } });\n`);
    const env = { ...process.env, MOTION_BASE_URL: `http://127.0.0.1:${server.address().port}`, CI: '' };
    const out = await new Promise((ok, fail) => {
      const child = spawn(process.execPath,
        [join(nodeModules, '@playwright', 'test', 'cli.js'), 'test', '--reporter=json'],
        { cwd: work, env });
      let stdout = '', stderr = '';
      child.stdout.on('data', (d) => { stdout += d; });
      child.stderr.on('data', (d) => { stderr += d; });
      child.on('error', fail);
      child.on('close', () => ok({ stdout, stderr }));
    });
    let report;
    try { report = JSON.parse(out.stdout); } catch {
      assert.fail(`Playwright printed no JSON report:\n${out.stderr}\n${out.stdout.slice(0, 2000)}`);
    }
    const tests = [];
    const walk = (s) => {
      for (const sp of s.specs || []) for (const t of sp.tests) tests.push({ title: sp.title, status: t.status });
      (s.suites || []).forEach(walk);
    };
    report.suites.forEach(walk);
    assert.ok(tests.length > 0, `no tests ran:\n${out.stderr}`);
    return tests;
  } finally {
    server.close();
    rmSync(work, { recursive: true, force: true });
  }
}

const bad = (t) => t.status !== 'expected' && t.status !== 'skipped';
const names = (ts) => ts.filter(bad).map((t) => `${t.title} (${t.status})`);

test('the template spec and the fixture spec pass on §2 as written', { skip }, async () => {
  const tests = await run(JS);
  assert.deepEqual(names(tests), [], 'a test failed on the snippet as it stands');
  // Only the stats test may skip (the fixture has no hero stats); the rest must really run.
  const skipped = tests.filter((t) => t.status === 'skipped').map((t) => t.title);
  assert.deepEqual(skipped, ['hero stats settle on their published values']);
});

// Each line of §2's script, deleted: the spec that guards it must go red.
const MUTATIONS = [
  { drop: "if (heading.getBoundingClientRect().top < window.innerHeight) return;",
    red: ['no heading already on screen at load is hidden, at any viewport'] },
  { drop: "if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;",
    red: ['nothing is hidden and nothing is animating'] },
  { drop: "if (location.hash || (nav && nav.type !== 'navigate')) return;",
    red: ['a load at a fragment hides nothing', 'a reload hides nothing', 'back/forward hides nothing'] },
];
for (const m of MUTATIONS) {
  test(`deleting "${m.drop.slice(0, 48)}…" turns the guarding spec red`, { skip }, async () => {
    const lines = JS.split('\n');
    const at = lines.findIndex((l) => l.trim() === m.drop);
    assert.ok(at >= 0, `§2's script no longer has the line: ${m.drop}`);
    lines.splice(at, 1);
    const tests = await run(lines.join('\n'));
    // Others may go red too (a heading revealed at load is still fading when the print test
    // looks); the guarding specs must be among them.
    const red = tests.filter(bad).map((t) => t.title);
    for (const title of m.red) assert.ok(red.includes(title), `"${title}" stayed green; red: ${red.join(' | ')}`);
  });
}

// A CONFIG.revealClass that is not the script's class would make every class check look at
// nothing: the tests that rely on it must fail and say so, not pass.
test('a revealClass the script never adds turns the class checks red', { skip }, async () => {
  const wrong = "revealClass: 'reveal',";
  const tests = await run(JS, (text) => {
    assert.ok(text.includes(wrong), `motion.spec.ts no longer has the line: ${wrong}`);
    return text.replace(wrong, "revealClass: 'no-such-class',");
  });
  const red = tests.filter(bad).map((t) => t.title);
  for (const title of ['no heading already on screen at load is hidden, at any viewport',
    'nothing is hidden and nothing is animating']) {
    assert.ok(red.includes(title), `"${title}" stayed green; red: ${red.join(' | ')}`);
  }
});
