import type { FormFieldDefinition } from "./form-field-definition";
import type { FormMessages } from "./form-messages";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const MIN_PHONE_DIGITS = 8;

export function validateForm(
  fields: FormFieldDefinition[],
  values: Record<string, string>,
  messages: FormMessages,
): Record<string, string> {
  const errors: Record<string, string> = {};
  for (const field of fields) {
    const value = (values[field.name] ?? "").trim();
    if (!value) {
      if (field.required) errors[field.name] = messages.required;
      continue;
    }
    if (field.type === "tel" && value.replace(/\D/g, "").length < MIN_PHONE_DIGITS) {
      errors[field.name] = messages.invalidPhone;
    }
    if (field.type === "email" && !EMAIL_PATTERN.test(value)) {
      errors[field.name] = messages.invalidEmail;
    }
  }
  return errors;
}
