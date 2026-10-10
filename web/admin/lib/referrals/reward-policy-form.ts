import type { RewardKind } from "./reward-kind";
import type { RewardPolicy } from "./reward-policy";
import type { RewardPolicyRequest } from "./reward-policy-request";

export type RewardPolicyForm = {
  enabled: boolean;
  kind: RewardKind;
  value: string;
  maxDiscount: string;
  minimumOrder: string;
  validDays: string;
};

export const EMPTY_POLICY_FORM: RewardPolicyForm = {
  enabled: true,
  kind: "FIXED",
  value: "",
  maxDiscount: "",
  minimumOrder: "",
  validDays: "30",
};

export function formOfPolicy(policy: RewardPolicy | null): RewardPolicyForm {
  if (!policy) return EMPTY_POLICY_FORM;
  return {
    enabled: policy.enabled,
    kind: policy.kind,
    value: policy.kind === "PERCENTAGE" ? String(policy.value / 100) : String(policy.value),
    maxDiscount: policy.maxDiscountMinorUnits === null ? "" : String(policy.maxDiscountMinorUnits),
    minimumOrder: policy.minimumOrderMinorUnits === null ? "" : String(policy.minimumOrderMinorUnits),
    validDays: String(policy.validDays),
  };
}

function wholeNumber(text: string, label: string, minimum: number, maximum?: number): number {
  const trimmed = text.trim();
  if (!/^\d+$/.test(trimmed)) throw new Error(`${label} must be a whole number.`);
  const value = Number(trimmed);
  if (value < minimum || (maximum !== undefined && value > maximum)) {
    throw new Error(maximum === undefined ? `${label} must be at least ${minimum}.` : `${label} must be between ${minimum} and ${maximum}.`);
  }
  return value;
}

function optionalAmount(text: string, label: string): number | undefined {
  return text.trim() === "" ? undefined : wholeNumber(text, label, 1);
}

export function policyRequestOf(form: RewardPolicyForm): RewardPolicyRequest {
  let value: number;
  if (form.kind === "PERCENTAGE") {
    const percent = Number(form.value.trim().replace(",", "."));
    if (!Number.isFinite(percent) || percent <= 0 || percent > 100) throw new Error("The percentage must be between 0 and 100.");
    value = Math.round(percent * 100);
  } else {
    value = wholeNumber(form.value, "The amount", 1);
  }
  return {
    enabled: form.enabled,
    kind: form.kind,
    value,
    maxDiscountMinorUnits: form.kind === "PERCENTAGE" ? optionalAmount(form.maxDiscount, "The largest discount") : undefined,
    minimumOrderMinorUnits: optionalAmount(form.minimumOrder, "The minimum order"),
    validDays: wholeNumber(form.validDays, "The validity", 1, 365),
  };
}
