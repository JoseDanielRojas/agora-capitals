import { describe, expect, it } from "vitest";
import { gateRoute } from "./route-gate";

const anon = { authenticated: false, aal: null } as const;
const aal1 = { authenticated: true, aal: "aal1" } as const;
const aal2 = { authenticated: true, aal: "aal2" } as const;

describe("gateRoute", () => {
  it("lets public pages through", () => {
    expect(gateRoute("/", anon)).toBeNull();
    expect(gateRoute("/diagnostico", anon)).toBeNull();
    expect(gateRoute("/dashboards-are-not-dashboard", anon)).toBeNull();
  });

  it("sends anonymous dashboard visitors to login, keeping the target", () => {
    expect(gateRoute("/dashboard", anon)).toBe("/login?next=%2Fdashboard");
    expect(gateRoute("/dashboard/mi-capital", anon)).toBe("/login?next=%2Fdashboard%2Fmi-capital");
  });

  it("lets signed-in users into the dashboard", () => {
    expect(gateRoute("/dashboard", aal1)).toBeNull();
  });

  it("requires a session for every admin path, including MFA", () => {
    expect(gateRoute("/admin", anon)).toBe("/login?next=%2Fadmin");
    expect(gateRoute("/admin/mfa", anon)).toBe("/login?next=%2Fadmin%2Fmfa");
  });

  it("sends admins without MFA (aal1) to the MFA challenge", () => {
    expect(gateRoute("/admin", aal1)).toBe("/admin/mfa");
    expect(gateRoute("/admin/clientes", aal1)).toBe("/admin/mfa");
    expect(gateRoute("/admin/mfa", aal1)).toBeNull();
  });

  it("lets aal2 sessions into admin", () => {
    expect(gateRoute("/admin/clientes", aal2)).toBeNull();
  });
});
