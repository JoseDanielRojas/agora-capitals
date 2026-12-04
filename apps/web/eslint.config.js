import { clientRestrictedImports } from "@agora/config/eslint/restricted-imports";
import nextCoreWebVitals from "eslint-config-next/core-web-vitals";
import nextTypescript from "eslint-config-next/typescript";
import prettier from "eslint-config-prettier";

const eslintConfig = [
  { ignores: [".next/**", "playwright-report/**", "test-results/**", "next-env.d.ts"] },
  ...nextCoreWebVitals,
  ...nextTypescript,
  {
    rules: {
      "@typescript-eslint/no-explicit-any": "error",
      "@typescript-eslint/consistent-type-imports": "error",
    },
  },
  {
    // Client-side code must never import server-only modules (service_role key, secrets).
    // Applies to shared components and the browser Supabase client. Files with
    // "use client" anywhere else are additionally protected by `import "server-only"`
    // in every src/server/** module, which fails the build.
    files: ["src/components/**", "src/lib/supabase/browser.ts", "src/app/**/*.client.tsx"],
    rules: { "no-restricted-imports": ["error", clientRestrictedImports] },
  },
  prettier,
];

export default eslintConfig;
