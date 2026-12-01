import { defineConfig } from "orval";

// Generates the typed client and TanStack Query hooks from the API contract.
// Run: pnpm generate:api (from apps/web). CI fails if the output differs from what is committed.
export default defineConfig({
  rise: {
    input: "../../../../contracts/openapi/rise-api.yaml",
    output: {
      mode: "tags-split",
      target: "src/generated",
      schemas: "src/generated/model",
      client: "react-query",
      httpClient: "fetch",
      baseUrl: { getBaseUrlFromSpecification: false, baseUrl: "" },
      override: {
        mutator: { path: "src/http.ts", name: "riseFetch" },
      },
      clean: true,
    },
  },
});
