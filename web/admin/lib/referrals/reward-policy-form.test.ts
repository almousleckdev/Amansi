import { describe, expect, it } from "vitest";
import { describeReward } from "./presentation";
import type { RewardPolicy } from "./reward-policy";
import { EMPTY_POLICY_FORM, formOfPolicy, policyRequestOf, type RewardPolicyForm } from "./reward-policy-form";

const form = (change: Partial<RewardPolicyForm>): RewardPolicyForm => ({ ...EMPTY_POLICY_FORM, value: "1000", ...change });

describe("policyRequestOf", () => {
  it("turns a fixed amount into a request", () => {
    expect(policyRequestOf(form({ minimumOrder: "3000", validDays: "30" }))).toEqual({
      enabled: true,
      kind: "FIXED",
      value: 1000,
      maxDiscountMinorUnits: undefined,
      minimumOrderMinorUnits: 3000,
      validDays: 30,
    });
  });

  it("turns a percentage into basis points and keeps the cap", () => {
    expect(policyRequestOf(form({ kind: "PERCENTAGE", value: "12.5", maxDiscount: "2000" }))).toMatchObject({
      kind: "PERCENTAGE",
      value: 1250,
      maxDiscountMinorUnits: 2000,
    });
    expect(policyRequestOf(form({ kind: "PERCENTAGE", value: "15,5" })).value).toBe(1550);
  });

  it("ignores a cap on a fixed amount", () => {
    expect(policyRequestOf(form({ maxDiscount: "5000" })).maxDiscountMinorUnits).toBeUndefined();
  });

  it("can turn a side off", () => {
    expect(policyRequestOf(form({ enabled: false })).enabled).toBe(false);
  });

  it.each([
    [{ value: "" }, "The amount must be a whole number."],
    [{ value: "0" }, "The amount must be at least 1."],
    [{ value: "12.5" }, "The amount must be a whole number."],
    [{ value: "abc" }, "The amount must be a whole number."],
    [{ kind: "PERCENTAGE" as const, value: "0" }, "The percentage must be between 0 and 100."],
    [{ kind: "PERCENTAGE" as const, value: "101" }, "The percentage must be between 0 and 100."],
    [{ minimumOrder: "-5" }, "The minimum order must be a whole number."],
    [{ validDays: "0" }, "The validity must be between 1 and 365."],
    [{ validDays: "366" }, "The validity must be between 1 and 365."],
    [{ validDays: "" }, "The validity must be a whole number."],
  ])("refuses %j", (change, message) => {
    expect(() => policyRequestOf(form(change))).toThrow(message);
  });
});

describe("formOfPolicy", () => {
  const policy: RewardPolicy = {
    id: "p1",
    side: "INVITER",
    version: 3,
    enabled: false,
    kind: "PERCENTAGE",
    value: 1500,
    maxDiscountMinorUnits: 2000,
    minimumOrderMinorUnits: null,
    validDays: 14,
    createdBy: "a1",
    createdAt: "2026-10-10T12:00:00Z",
  };

  it("fills the form from the current policy, showing percentages as percentages", () => {
    expect(formOfPolicy(policy)).toEqual({ enabled: false, kind: "PERCENTAGE", value: "15", maxDiscount: "2000", minimumOrder: "", validDays: "14" });
  });

  it("starts empty when nothing is set yet", () => {
    expect(formOfPolicy(null)).toEqual(EMPTY_POLICY_FORM);
  });

  it("round trips", () => {
    expect(policyRequestOf(formOfPolicy(policy))).toEqual({
      enabled: false,
      kind: "PERCENTAGE",
      value: 1500,
      maxDiscountMinorUnits: 2000,
      minimumOrderMinorUnits: undefined,
      validDays: 14,
    });
  });
});

describe("describeReward", () => {
  it("describes a fixed reward with its conditions", () => {
    expect(describeReward("FIXED", 1000, null, 3000, 30)).toBe("1 000 FCFA off, on orders of 3 000 FCFA or more, valid for 30 days");
  });

  it("describes a capped percentage", () => {
    expect(describeReward("PERCENTAGE", 1500, 2000, null)).toBe("15 % off, up to 2 000 FCFA");
  });
});
