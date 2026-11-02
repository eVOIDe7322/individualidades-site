import { defineConfig, devices } from "@playwright/test";
export default defineConfig({
  testDir: "./tests/e2e", testMatch: "template-authoring.spec.ts", workers: 1, fullyParallel: false,
  timeout: 120000, reporter: [["list"], ["json", { outputFile: "tmp/rq025-ui/playwright.json" }]], outputDir: "tmp/rq025-ui/results",
  use: { baseURL: "http://127.0.0.1:4175", trace: "off", viewport: { width: 1440, height: 960 } },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"], viewport: { width: 1440, height: 960 } } }],
});
