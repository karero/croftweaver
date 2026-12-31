// Tests for the starter's tests/_browser-ready.ts, run by `playwright test` on the shipped config without
// its web server: when the check stays out, and that it launches as the tests do. The stop itself is a
// step of template-tests.yml.
// Needs the starter's node_modules and its Chromium (`npx playwright install chromium`); macOS or Linux:
//   MAKE_ICONS_NODE_MODULES=<the starter's node_modules> node --test skills/new-website/scripts/tests/browser-ready.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { chmodSync, cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const TEMPLATE = path.resolve(HERE, '..', '..', 'templates', 'astro');
const NODE_MODULES = process.env.MAKE_ICONS_NODE_MODULES;
assert.ok(NODE_MODULES && existsSync(path.join(NODE_MODULES, '@playwright', 'test')),
  'set MAKE_ICONS_NODE_MODULES to the starter\'s node_modules (npm ci in templates/astro)');
const { chromium } = createRequire(path.join(NODE_MODULES, 'x.js'))('@playwright/test');
const REAL = chromium.executablePath();
assert.ok(existsSync(REAL), `no Chromium at ${REAL}: run npx playwright install chromium`);

const OPENS_A_PAGE = "import { test } from '@playwright/test';\ntest('opens a page', async ({ page }) => { await page.setContent('<p>x</p>'); });\n";
const NO_PAGE = "import { test } from '@playwright/test';\ntest('opens no page', () => {});\n";

// Runs one spec with no pinned browser. `fallback` is the body of the cloud folder's browser file, or
// none; `override` is added to the shipped config, `args` to the command line. A fallback may note each start in $STARTS.
function run(spec, { fallback, override = '', args = [] }) {
  const root = mkdtempSync(path.join(tmpdir(), 'pwready-'));
  const site = path.join(root, 'site');
  const cloud = path.join(root, 'cloud');
  const starts = path.join(root, 'starts');
  mkdirSync(path.join(site, 'tests'), { recursive: true });
  for (const file of ['playwright.config.ts', 'package.json', path.join('tests', '_browser-ready.ts')]) {
    cpSync(path.join(TEMPLATE, file), path.join(site, file));
  }
  symlinkSync(NODE_MODULES, path.join(site, 'node_modules'));
  writeFileSync(path.join(site, 'tests', 'one.spec.ts'), spec);
  writeFileSync(path.join(site, 'run.config.ts'), `import { devices } from '@playwright/test';
import base from './playwright.config';
export default { ...base, webServer: undefined, retries: 0, ${override} };
`);
  if (fallback) {
    const shell = path.join(cloud, 'chromium_headless_shell-9999', 'chrome-headless-shell-linux64', 'chrome-headless-shell');
    mkdirSync(path.dirname(shell), { recursive: true });
    writeFileSync(shell, `#!/bin/sh\n${fallback}\n`);
    chmodSync(shell, 0o755);
  }
  const r = spawnSync(process.execPath, [path.join(NODE_MODULES, '@playwright', 'test', 'cli.js'), 'test', '-c', 'run.config.ts', ...args],
    { cwd: site, encoding: 'utf8', env: { ...process.env, CI: '', PLAYWRIGHT_BROWSERS_PATH: path.join(root, 'none'), SITE_TEST_CLOUD_BROWSERS: cloud, STARTS: starts } });
  const launches = existsSync(starts) ? readFileSync(starts, 'utf8').trim().split('\n') : [];
  rmSync(root, { recursive: true, force: true });
  return { status: r.status, out: r.stdout + r.stderr, launches };
}

const posix = { skip: process.platform === 'win32' && 'the fallback browser is a shell script' };

test('the pinned browser is missing and the fallback works: the tests run', posix, () => {
  const r = run(OPENS_A_PAGE, { fallback: `exec "${REAL}" "$@"` });
  assert.equal(r.status, 0, r.out);
  assert.match(r.out, /1 passed/);
});

test('a browser that is there but cannot start gets Playwright\'s error, not the install command', posix, () => {
  const r = run(OPENS_A_PAGE, { fallback: 'exit 1' });
  assert.equal(r.status, 1, r.out);
  assert.match(r.out, /browserType\.launch:/);
  assert.match(r.out, /1 failed/); // the test ran and reported it, not the check
  assert.doesNotMatch(r.out, /so no test ran/);
});

test('`use.headless` wins over launchOptions.headless, for the check as for the tests', posix, () => {
  const r = run(OPENS_A_PAGE, {
    fallback: 'echo "$*" >> "$STARTS"; exit 1',
    override: 'use: { ...base.use, headless: false, launchOptions: { ...base.use.launchOptions, headless: true } }',
  });
  assert.equal(r.launches.length, 2, r.out); // the check, then the test
  for (const args of r.launches) assert.doesNotMatch(args, /--headless/);
});

test('`use.channel` wins over launchOptions.channel', () => {
  // With no browser at all, only the channel the tests use gives the missing-browser error.
  const r = run(OPENS_A_PAGE, { override: "use: { ...base.use, channel: 'chromium', launchOptions: { channel: 'no-such-channel' } }" });
  assert.equal(r.status, 1, r.out);
  assert.match(r.out, /so no test ran/);
});

test('a first project that is not Chromium is not asked for Chromium', () => {
  const r = run(NO_PAGE, { override: "projects: [{ name: 'firefox', use: { ...devices['Desktop Firefox'] } }]" });
  assert.equal(r.status, 0, r.out);
  assert.match(r.out, /1 passed/);
});

const TWO = "projects: [{ name: 'firefox', use: { ...devices['Desktop Firefox'] } }, { name: 'chromium', use: { ...devices['Desktop Chrome'] } }]";

test('a later Chromium project is checked too', () => {
  const r = run(NO_PAGE, { override: TWO });
  assert.equal(r.status, 1, r.out);
  assert.match(r.out, /so no test ran/);
});

test('a project that --project leaves out is not asked for its browser', () => {
  const chromiumFirst = "projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }, { name: 'firefox', use: { ...devices['Desktop Firefox'] } }]";
  const r = run(NO_PAGE, { override: chromiumFirst, args: ['--project=firefox'] });
  assert.equal(r.status, 0, r.out);
  assert.match(r.out, /1 passed/);
});

test('a Playwright that does not say which projects are selected: the first is checked, nothing crashes', () => {
  const spec = `import { test } from '@playwright/test';
import browserReady from './_browser-ready';
test('called as an older Playwright calls it', async () => {
  await browserReady({ projects: [{ use: { browserName: 'firefox' } }, { use: {} }] } as never);
});
`;
  const r = run(spec, { override: "projects: [{ name: 'firefox', use: { ...devices['Desktop Firefox'] } }]" });
  assert.equal(r.status, 0, r.out);
  assert.match(r.out, /1 passed/);
});
