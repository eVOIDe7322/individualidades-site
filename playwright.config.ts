import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
  testDir: "./tests/e2e",
  // These journeys require the guarded local fixture and its dedicated config.
  testIgnore: [
    "**/sheet-creation.spec.ts",
    "**/sheet-editing.spec.ts",
    "**/sheet-catalogs.spec.ts",
    "**/official-abilities.spec.ts",
    "**/training-formulas.spec.ts",
    "**/structured-abilities.spec.ts",
    "**/technique-modifications.spec.ts",
    "**/technique-editor.spec.ts",
    "**/sheet-sharing.spec.ts",
    "**/admin-invitations.spec.ts",
  ],
  fullyParallel: true,
  reporter: "list",
  use: { baseURL: "http://127.0.0.1:4173", trace: "retain-on-failure" },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
  ...(process.env.E2E_EXTERNAL_SERVER
    ? {}
    : {
        webServer: {
          command: "pnpm --filter @individualidades/web dev --host 127.0.0.1 --port 4173 --strictPort",
          url: "http://127.0.0.1:4173",
          reuseExistingServer: !process.env.CI,
          timeout: 30_000,
        },
      }),
});
