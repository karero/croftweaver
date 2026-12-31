import { chromium, type FullConfig } from '@playwright/test';

const MISSING =
  "Playwright's browser is not installed on this computer, so no test ran. Run this once, then try again:\n\n    npx playwright install chromium\n";

// Runs once before the first test: without a browser, each test that opens a page fails on its own.
// Each selected project is launched as its tests are; any other launch error is left to the tests.
export default async function browserReady(config: FullConfig): Promise<void> {
  // The selected projects only (--project), not ones they merely depend on; Playwright's UI mode
  // counts every project as selected. A Playwright that does not say gets the first one checked.
  const { filteredProjects } = config as FullConfig & { filteredProjects?: FullConfig['projects'] };
  for (const project of filteredProjects ?? config.projects.slice(0, 1)) {
    const { browserName, defaultBrowserType, headless, channel, launchOptions } = project.use;
    if ((browserName ?? defaultBrowserType ?? 'chromium') !== 'chromium') continue;
    try {
      // As for the tests, `use.headless` and `use.channel` win over launchOptions.
      const options = { ...launchOptions, headless: headless ?? launchOptions?.headless, channel: channel ?? launchOptions?.channel };
      await (await chromium.launch(options)).close();
    } catch (error) {
      if (String(error).includes("Executable doesn't exist")) throw new Error(MISSING);
    }
  }
}
