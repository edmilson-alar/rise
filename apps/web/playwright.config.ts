import { defineConfig } from "@playwright/test";

/**
 * Screenshots of every Merchant Portal and Rise Admin screen and state at 1440x900,
 * against a mocked API (e2e/mock.ts). Run: pnpm screenshots
 * Set PW_CHANNEL=chrome to use the installed Chrome instead of Playwright's Chromium.
 */
export default defineConfig({
  testDir: "e2e",
  outputDir: "e2e/.results",
  fullyParallel: true,
  workers: 4,
  reporter: [["list"]],
  use: {
    viewport: { width: 1440, height: 900 },
    deviceScaleFactor: 1,
    locale: "pt-PT",
    timezoneId: "Africa/Maputo",
    channel: process.env.PW_CHANNEL || undefined,
  },
  projects: [
    { name: "admin", testMatch: /admin\.spec\.ts/, use: { baseURL: "http://localhost:5181" } },
    { name: "portal", testMatch: /portal\.spec\.ts/, use: { baseURL: "http://localhost:5182" } },
  ],
  webServer: [
    { command: "pnpm --filter @rise/admin exec vite --port 5181 --strictPort", port: 5181, reuseExistingServer: true },
    { command: "pnpm --filter @rise/merchant-portal exec vite --port 5182 --strictPort", port: 5182, reuseExistingServer: true },
  ],
});
