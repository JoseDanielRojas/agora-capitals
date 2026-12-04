import { describe, expect, it } from "vitest";
import { addMoney } from "./index";

describe("addMoney", () => {
  it("adds integer minor units without float error", () => {
    expect(
      addMoney({ amountMinor: 10n, currency: "USD" }, { amountMinor: 20n, currency: "USD" }),
    ).toEqual({
      amountMinor: 30n,
      currency: "USD",
    });
  });

  it("refuses to add different currencies", () => {
    expect(() =>
      addMoney({ amountMinor: 1n, currency: "USD" }, { amountMinor: 1n, currency: "CRC" }),
    ).toThrow(/Currency mismatch/);
  });
});
