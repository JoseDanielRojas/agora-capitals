import { describe, expect, it } from "vitest";
import { isDiagnosticResult } from "./index";

describe("isDiagnosticResult", () => {
  it("accepts the three DB enum values", () => {
    expect(["not_ready", "preparing", "ready"].every(isDiagnosticResult)).toBe(true);
  });

  it("rejects anything else", () => {
    expect(isDiagnosticResult("listo")).toBe(false);
    expect(isDiagnosticResult(null)).toBe(false);
  });
});
