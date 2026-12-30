import { chromium, type FullConfig } from '@playwright/test';

const MISSING =
  "Playwright's browser is not installed on this computer, so no test ran. Run this once, then try again:\n\n    npx playwright install chromium\n";

// Runs once before the first test: without a browser, every test would fail with its own launch error.
// It launches as the tests do; any other launch error is left for the tests to report.
export default async function browserReady(config: FullConfig): Promise<void> {
  const { browserName, defaultBrowserType, headless, channel, launchOptions } = config.projects[0].use;
  if ((browserName ?? defaultBrowserType ?? 'chromium') !== 'chromium') return;
  try {
    await (await chromium.launch({ headless, channel, ...launchOptions })).close();
  } catch (error) {
    if (String(error).includes("Executable doesn't exist")) throw new Error(MISSING);
  }
}
