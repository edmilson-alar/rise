import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "jsdom",
    globals: true, // lets Testing Library clean up the DOM after each test
  },
});
