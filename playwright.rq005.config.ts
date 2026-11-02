import { defineConfig, devices } from "@playwright/test";
export default defineConfig({
  testDir: "./tests/e2e", testMatch: ["sheet-creation.spec.ts", "sheet-editing.spec.ts", "sheet-catalogs.spec.ts", "official-abilities.spec.ts", "training-formulas.spec.ts", "structured-abilities.spec.ts", "technique-modifications.spec.ts", "technique-editor.spec.ts", "sheet-sharing.spec.ts", "admin-invitations.spec.ts", "template-management.spec.ts"], fullyParallel: false, workers: 1,
  timeout: 45_000, reporter: [["list"], ["json", { outputFile: "tmp/rq006-playwright.json" }]], outputDir: "test-results/rq005",
  use: { baseURL: "http://127.0.0.1:4175", trace: "retain-on-failure" },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
});
