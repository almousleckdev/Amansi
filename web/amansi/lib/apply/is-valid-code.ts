import { OTP_PATTERN } from "@/lib/validation/otp-code";

export function isValidCode(value: unknown): value is string {
  return typeof value === "string" && OTP_PATTERN.test(value);
}
