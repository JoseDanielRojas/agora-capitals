import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";

// specs/001-foundation acceptance criteria covered by end-to-end checks.

test("AC-001.2 / AC-001.8: placeholder home renders in Spanish with the AGORA theme", async ({
  page,
}) => {
  await page.goto("/");
  await expect(page.locator("html")).toHaveAttribute("lang", "es-CR");
  await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
  const bg = await page.evaluate(() => getComputedStyle(document.documentElement).backgroundColor);
  expect(bg).toBe("rgb(11, 15, 20)");
});

test("AC-001.8: home has no detectable accessibility violations", async ({ page }) => {
  await page.goto("/");
  const results = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa"]).analyze();
  expect(results.violations).toEqual([]);
});

test("AC-001.9: security headers are set", async ({ request }) => {
  for (const path of ["/", "/login"]) {
    const response = await request.get(path);
    const headers = response.headers();
    expect(headers["strict-transport-security"]).toContain("max-age=");
    expect(headers["x-content-type-options"]).toBe("nosniff");
    expect(headers["referrer-policy"]).toBe("strict-origin-when-cross-origin");
    expect(headers["permissions-policy"]).toContain("camera=()");
    expect(headers["x-powered-by"]).toBeUndefined();

    const csp = headers["content-security-policy"] ?? "";
    expect(csp).toContain("default-src 'self'");
    expect(csp).toContain("frame-ancestors 'none'");
    expect(csp).toMatch(/script-src 'self' 'nonce-[^']+'/);
  }
});

test("AC-001.9: the page runs with the nonce CSP (no blocked scripts)", async ({ page }) => {
  const violations: string[] = [];
  page.on("console", (msg) => {
    if (msg.type() === "error" && /Content Security Policy/i.test(msg.text())) {
      violations.push(msg.text());
    }
  });
  await page.goto("/");
  await page.waitForLoadState("networkidle");
  expect(violations).toEqual([]);
});

test("T-001.08: unauthenticated /dashboard redirects to /login", async ({ page }) => {
  await page.goto("/dashboard");
  await expect(page).toHaveURL(/\/login\?next=%2Fdashboard$/);
});

test("T-001.08: unauthenticated /admin redirects to /login", async ({ page }) => {
  await page.goto("/admin/clientes");
  await expect(page).toHaveURL(/\/login\?next=%2Fadmin%2Fclientes$/);
});
