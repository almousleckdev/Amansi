import { E164_PATTERN } from "@/lib/validation/phone-number";

export function isValidPhone(value: unknown): value is string {
  return typeof value === "string" && E164_PATTERN.test(value);
}
