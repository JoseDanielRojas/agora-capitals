import { type Linter as LinterTypes, Linter } from "eslint";
import { describe, expect, it } from "vitest";
import { clientRestrictedImports } from "../eslint/restricted-imports.js";

// AC-001.7: client code must not be able to import server-only modules.
const linter = new Linter({ configType: "flat" });
const config: LinterTypes.Config[] = [
  {
    languageOptions: { ecmaVersion: 2022, sourceType: "module" },
    rules: { "no-restricted-imports": ["error", clientRestrictedImports] },
  },
];

const lint = (code: string) => linter.verify(code, config);

describe("no-restricted-imports for client code", () => {
  it.each([
    'import { supabaseAdmin } from "@/server/supabase-admin";',
    'import x from "@/server";',
    'import x from "../server/supabase-admin";',
    'import x from "../../server/payments";',
  ])("rejects %s", (code) => {
    const messages = lint(code);
    expect(messages).toHaveLength(1);
    expect(messages[0]?.ruleId).toBe("no-restricted-imports");
  });

  it.each([
    'import { createClient } from "@/lib/supabase/browser";',
    'import { Button } from "@/components/ui/button";',
    'import { z } from "zod";',
  ])("allows %s", (code) => {
    expect(lint(code)).toHaveLength(0);
  });
});
