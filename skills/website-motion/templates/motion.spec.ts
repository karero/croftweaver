import { test, expect, type Page } from '@playwright/test';

// Guards the `website-motion` contract: decorative motion may never cost a
// visitor access to content. A heading stranded at opacity 0 is invisible text,
// not a missed animation.
//
// This file exists because that failure mode is silent everywhere else. The rest
// of the suite reads textContent, which a hidden element still returns, and
// a11y.spec.ts deliberately runs with reduced motion so axe sees a deterministic
// page. Without these tests the reveal could hide half the homepage and every
// other spec would still pass.
//
// Motion preference is set with page.emulateMedia, the form that worked on every
// Playwright version tried; the skill's §4 says what was measured for test.use.

// ── EDIT THIS BLOCK ──────────────────────────────────────────────────────────
// These are YOUR site's class names. The Astro scaffold ships none of them, so
// nothing here works until you point it at your own markup. Leave a value empty
// and the tests needing it skip with a stated reason, rather than throwing a
// selector error that reads like a product bug.
const CONFIG = {
  /** Headings the reveal is applied to. Required, or every test skips. */
  revealTargets: '.section-title, .section-subtitle',
  /** Hero stat numbers the count-up animates. Empty = site has no stats. */
  statNumbers: '.hero-stat-number',
  /** The stats' authored values, in DOM order. Empty = skip the snapshot. */
  publishedStats: [] as string[],
  /**
   * Animation names allowed to keep running under reduced motion. Should stay
   * empty: an entry here is a decision to ignore a visitor's stated preference,
   * not a convenience.
   */
  motionExceptions: [] as string[],
  /**
   * The class the reveal script puts on a heading it hides (§2 of the skill uses
   * `reveal`). The tests read the class, not the opacity: a heading hidden and
   * revealed again within one frame shows full opacity by `load`, and the class
   * is the only trace left.
   */
  revealClass: 'reveal',
  /**
   * The viewports the above-the-fold check runs at. On a site whose hero fills
   * the screen no heading is on screen at any of them, so that check alone looks
   * at nothing; the test therefore also reports a page taller than itself (see
   * there). These viewports cover the sites where a heading is on screen at load.
   */
  foldViewports: [
    { width: 1280, height: 720 },
    { width: 390, height: 844 },
    { width: 1920, height: 1080 },
  ],
};
// ─────────────────────────────────────────────────────────────────────────────

// opacity alone is not "visible": a refactor to visibility/display hides too, so
// every check below tests all three. Only opacity EXACTLY 0 counts as hidden —
// `< 1` would fail a design that legitimately sets a heading to opacity .85, and
// the reveal's hidden state is exactly 0 anyway. The probe is repeated inside each
// evaluate rather than shared: code crossing Playwright's browser boundary cannot
// close over a helper defined out here.
async function hiddenTargets(page: Page): Promise<string[]> {
  return page.locator(CONFIG.revealTargets).evaluateAll((els) =>
    els.filter((el) => {
      const s = getComputedStyle(el);
      return s.display === 'none' || s.visibility !== 'visible' || parseFloat(s.opacity) === 0;
    }).map((e) => (e.textContent ?? '').trim().slice(0, 40)));
}

// How many reveal targets carry the hiding class right now.
async function markedTargets(page: Page): Promise<number> {
  return page.evaluate(({ sel, cls }) =>
    [...document.querySelectorAll(sel)].filter((e) => e.classList.contains(cls)).length,
  { sel: CONFIG.revealTargets, cls: CONFIG.revealClass });
}

// The class checks below read CONFIG.revealClass. A wrong name makes every one of
// them look at nothing and pass, so the tests that rely on it call this first: it
// fails unless the script marks something on this page. It looks at a short window
// so that a page long enough to want a reveal has headings below the fold. A page
// whose headings all sit in the first 400px has nothing to reveal and fails here,
// on purpose and with a message that says why.
async function requireClassOnPage(page: Page): Promise<void> {
  await page.setViewportSize({ width: 1280, height: 400 });
  await page.emulateMedia({ reducedMotion: 'no-preference' });
  await page.goto('/');
  await page.waitForLoadState('load');
  expect(await markedTargets(page), `no reveal target carries "${CONFIG.revealClass}" in a ` +
    '1280x400 window — set CONFIG.revealClass to the class the reveal script adds, or ' +
    'the reveal script is not running on this page').toBeGreaterThan(0);
}

test.beforeEach(async ({ page }) => {
  test.skip(!CONFIG.revealTargets,
    "CONFIG.revealTargets is empty — point it at this site's headings");
  // The shipped defaults are examples, and they match nothing on a fresh
  // scaffold. Without this, an unconfigured copy runs every test against zero
  // elements: "no hidden headings" is trivially true, so the file reports green
  // while proving nothing at all — the worst possible outcome for a guard.
  await page.goto('/');
  const matched = await page.locator(CONFIG.revealTargets).count();
  test.skip(matched === 0,
    `CONFIG.revealTargets ("${CONFIG.revealTargets}") matched no elements — ` +
    'these are example class names; set them to this site\'s own.');
});

test.describe('with motion enabled', () => {
  test('no heading is left invisible after scrolling the whole page', async ({ page }) => {
    await page.emulateMedia({ reducedMotion: 'no-preference' });
    await page.goto('/');
    await page.waitForLoadState('load');

    // The effect has to be doing something, or the scroll-through below proves
    // nothing. NOT "every below-fold target is hidden": the reveal pairs a heading
    // with only its first following subtitle, so a section with two subtitles
    // legitimately leaves one alone. Skipped rather than failed when there is
    // nothing to hide. (What is on screen at load is the next test's business.)
    const { belowFold, hiddenTotal } = await page.evaluate(({ sel }) => {
      const els = [...document.querySelectorAll(sel)];
      return {
        belowFold: els.filter((e) => e.getBoundingClientRect().top >= window.innerHeight).length,
        hiddenTotal: els.filter((el) => {
          const s = getComputedStyle(el);
          return s.display === 'none' || s.visibility !== 'visible' || parseFloat(s.opacity) === 0;
        }).length,
      };
    }, { sel: CONFIG.revealTargets });
    test.skip(belowFold === 0,
      'no headings below the fold at this viewport — guard not applicable');
    expect(hiddenTotal, 'nothing was hidden despite headings below the fold — effect not running')
      .toBeGreaterThan(0);

    await page.evaluate(async () => {
      document.documentElement.style.scrollBehavior = 'auto';
      // Step by viewport, not a fixed 300px: on a tall page a short heading can sit
      // between two fixed samples and never be intersecting when one is taken.
      const step = Math.max(200, window.innerHeight * 0.8);
      for (let y = 0; y < document.body.scrollHeight; y += step) {
        window.scrollTo({ top: y, behavior: 'instant' as ScrollBehavior });
        await new Promise((r) => setTimeout(r, 25));
      }
    });

    await expect
      .poll(() => hiddenTargets(page), {
        message: 'headings still invisible after a full scroll-through',
        timeout: 5000,
      })
      .toEqual([]);
  });

  test('no heading already on screen at load is hidden, at any viewport', async ({ page }) => {
    // Anything on screen at load must be left alone, or it visibly flashes out and
    // fades back in. Reads the class, not the opacity: a heading hidden and
    // revealed again within one frame shows full opacity by `load`.
    // Headings on screen at load whose hiding state shows: the class, or any of
    // the three hidden properties. Decided element by element in the page.
    const flashed = () => page.evaluate(({ sel, cls }) =>
      [...document.querySelectorAll(sel)]
        .filter((el) => el.getBoundingClientRect().top < window.innerHeight)
        .filter((el) => {
          const s = getComputedStyle(el);
          return el.classList.contains(cls) || s.display === 'none' ||
            s.visibility !== 'visible' || parseFloat(s.opacity) === 0;
        }).map((e) => (e.textContent ?? '').trim().slice(0, 40)),
    { sel: CONFIG.revealTargets, cls: CONFIG.revealClass });

    await page.emulateMedia({ reducedMotion: 'no-preference' });
    for (const size of CONFIG.foldViewports) {
      await page.setViewportSize(size);
      await page.goto('/');
      await page.waitForLoadState('load');
      expect(await flashed(),
        `a heading already on screen at ${size.width}x${size.height} was hidden — it flashes on load`)
        .toEqual([]);
    }

    // The viewports above can all be filled by the hero, so that loop alone may
    // look at nothing: with the fold check deleted it still passes. Report a
    // window taller than any page instead, so that every heading is "on screen"
    // by the script's own measure, and none may be hidden. A script that measures
    // the fold some other way than window.innerHeight needs that way stubbed here.
    await requireClassOnPage(page);
    await page.addInitScript(() =>
      Object.defineProperty(window, 'innerHeight', { get: () => 1e6 }));
    await page.goto('/');
    await page.waitForLoadState('load');
    expect(await page.locator(CONFIG.revealTargets).count(), 'no reveal target to look at')
      .toBeGreaterThan(0);
    // With innerHeight reported as 1e6 every target counts as on screen, so the
    // check above looks at all of them.
    expect(await flashed(), 'a heading was hidden although the window was taller than the page — ' +
      'the fold check is missing, or measures something other than window.innerHeight').toEqual([]);
  });

  test('reveal targets are visible when printing', async ({ page }) => {
    await page.emulateMedia({ reducedMotion: 'no-preference' });
    await page.goto('/');
    await page.waitForLoadState('load');
    // Deliberately WITHOUT scrolling: the below-fold headings are hidden right
    // now, which is exactly the state a print captures. Printing never scrolls,
    // so IntersectionObserver never fires and only the print override saves
    // them. Delete that override and this is the only test that notices.
    await page.emulateMedia({ media: 'print' });
    expect(await hiddenTargets(page), 'headings would print blank').toEqual([]);
  });

  test('hero stats settle on their published values', async ({ page }) => {
    test.skip(!CONFIG.statNumbers || CONFIG.publishedStats.length === 0,
      'CONFIG.statNumbers / publishedStats not set — site has no hero stats');
    await page.emulateMedia({ reducedMotion: 'no-preference' });
    await page.goto('/');
    // Pins the published figures — they are real claims and should not change
    // silently. Deliberately NOT a test of the count-up: the final frame restores
    // the authored string, so this also passes with the animation dead. Catching
    // a broken parse mid-flight means sampling a ~1.4s rAF animation, which is
    // flakiness this gate declines to buy.
    await expect(page.locator(CONFIG.statNumbers))
      .toHaveText(CONFIG.publishedStats, { timeout: 5000 });
  });
});

test.describe('with reduced motion', () => {
  test('nothing is hidden and nothing is animating', async ({ page }) => {
    await requireClassOnPage(page);
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await page.goto('/');
    await page.waitForLoadState('load');

    expect(await hiddenTargets(page), 'content hidden despite reduced motion').toEqual([]);

    // The script's own bail. Under reduce it must add nothing: the CSS override
    // below is the second line of defence, and without this the first one can be
    // deleted unnoticed. requireClassOnPage above shows the class name is real on
    // this page, so a zero here is not for want of looking.
    expect(await markedTargets(page),
      `the reveal script added "${CONFIG.revealClass}" under reduced motion — its bail is gone`)
      .toBe(0);

    // scroll-behavior is not an animation, so getAnimations below cannot see it.
    // It has to be asserted on its own or a smooth-scrolling page passes while
    // sitting idle — which is exactly the scaffold's default.
    expect(await page.evaluate(() => getComputedStyle(document.documentElement).scrollBehavior),
      'smooth scrolling still on under reduced motion').toBe('auto');

    // Enumerated, not named: listing selectors only catches animations you already
    // thought of, and throws on a site that lacks them. Note document.getAnimations()
    // takes NO arguments — it is already document-wide, pseudo-elements included;
    // the {subtree:true} option belongs to Element.getAnimations().
    const enumerate = () => page.evaluate((allowed) =>
      document.getAnimations()
        .filter((a) => a.playState === 'running' || a.playState === 'pending')
        .map((a) => {
          // animationName/transitionProperty live on CSSAnimation/CSSTransition,
          // which is what Chromium returns. On an engine that returns plain
          // Animation objects these all read "unnamed" — still caught, just not
          // individually nameable, so motionExceptions would not filter them.
          const anim = a as Animation & { animationName?: string; transitionProperty?: string };
          return anim.animationName ?? anim.transitionProperty ?? 'unnamed';
        })
        .filter((name) => !allowed.includes(name)),
      CONFIG.motionExceptions);

    // Immediately AND after settling: a forbidden animation shorter than the
    // settle delay would otherwise finish before anyone looked.
    expect(await enumerate(), 'animating at load under reduced motion').toEqual([]);
    await page.waitForTimeout(600); // let any legitimate transition finish
    expect(await enumerate(), 'still animating under reduced motion').toEqual([]);

    // Neither assertion above can catch a mis-ordered CSS override on its own:
    // the reveal's JS bails under reduce, so the hiding class is never added and
    // the stylesheet path is never exercised. Force it on to prove the CSS
    // itself honours the preference.
    const forced = await page.evaluate(({ sel, cls }) => {
      // The whole selector, not just its first comma-separated part: a config
      // whose first selector matches nothing would otherwise skip this silently.
      const el = document.querySelector(sel);
      if (!el) return null;
      el.classList.add(cls);
      const s = getComputedStyle(el);
      const state = { display: s.display, visibility: s.visibility, opacity: s.opacity };
      el.classList.remove(cls);
      return state;
    }, { sel: CONFIG.revealTargets, cls: CONFIG.revealClass });
    expect(forced, 'no reveal target found to force the CSS path against').not.toBeNull();
    expect(forced, 'the .reveal rule still hides under reduced motion — is the override ' +
      'placed BEFORE the rule it overrides?')
      .toEqual({ display: forced!.display, visibility: 'visible', opacity: '1' });
  });
});
