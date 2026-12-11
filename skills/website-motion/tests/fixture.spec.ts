import { test, expect } from '@playwright/test';

// Tests of the §2 snippet itself, run by motion-fixture.test.mjs against a page
// built from SKILL.md's own code blocks. The template's motion.spec.ts is run
// there too, in the same folder.

const hiding = (page: import('@playwright/test').Page) =>
  page.evaluate(() => document.querySelectorAll('.reveal').length);

test.describe('loads the browser scrolls for itself', () => {
  test.beforeEach(async ({ page }) => {
    await page.emulateMedia({ reducedMotion: 'no-preference' });
    // Proof the zero counts below are not for want of looking: a plain load hides.
    await page.goto('/');
    await page.waitForLoadState('load');
    expect(await hiding(page), 'a plain load hid nothing — the fixture is not exercising §2')
      .toBeGreaterThan(0);
  });

  test('a load at a fragment hides nothing', async ({ page }) => {
    // From another page: from "/" a fragment is a same-document jump and runs no script.
    await page.goto('/blank.html');
    await page.goto('/#s5');
    await page.waitForLoadState('load');
    expect(await hiding(page)).toBe(0);
  });

  test('a reload hides nothing', async ({ page }) => {
    await page.reload();
    await page.waitForLoadState('load');
    expect(await hiding(page)).toBe(0);
  });

  test('back/forward hides nothing', async ({ page }) => {
    await page.goto('/blank.html');
    await page.goBack();
    await page.waitForLoadState('load');
    expect(new URL(page.url()).pathname).toBe('/');
    expect(await hiding(page)).toBe(0);
  });
});

test.describe('reduced motion forced with test.use', () => {
  test.use({ reducedMotion: 'reduce' });
  // The canary of §4, run on the Playwright version in the toolkit's lockfile.
  test('reaches the browser', async ({ page }) => {
    await page.goto('/');
    expect(await page.evaluate(() => matchMedia('(prefers-reduced-motion: reduce)').matches))
      .toBe(true);
  });
});

test('settling the reveal before axe leaves every heading at full opacity', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'no-preference' });
  await page.goto('/', { waitUntil: 'load' });
  expect(await hiding(page)).toBeGreaterThan(0);
  // The lines of SKILL.md §4.
  await page.evaluate(() =>
    document.querySelectorAll('.reveal').forEach((el) => el.classList.add('is-visible')));
  await page.waitForFunction(() =>
    [...document.querySelectorAll('.reveal')].every((el) => getComputedStyle(el).opacity === '1'));
});
