import { CONTACT_LIMITS } from "./contact-limits";
import type { ContactSubmission } from "./contact-submission";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function text(value: unknown, max: number): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 && trimmed.length <= max ? trimmed : null;
}

export function parseContactSubmission(input: Record<string, unknown> | null): ContactSubmission | null {
  if (!input) return null;
  const senderName = text(input.senderName, CONTACT_LIMITS.name);
  const senderEmail = text(input.senderEmail, CONTACT_LIMITS.email);
  const subject = text(input.subject, CONTACT_LIMITS.subject);
  const body = text(input.body, CONTACT_LIMITS.body);
  if (!senderName || !senderEmail || !subject || !body || !EMAIL_PATTERN.test(senderEmail)) return null;
  const phone = input.senderPhone === undefined || input.senderPhone === "" ? undefined : text(input.senderPhone, CONTACT_LIMITS.phone);
  if (phone === null) return null;
  return { senderName, senderEmail, subject, body, ...(phone ? { senderPhone: phone } : {}) };
}
