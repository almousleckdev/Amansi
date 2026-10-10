import type { FormFieldDefinition } from "./form-field-definition";

export function composeMessage(
  greeting: string,
  fields: FormFieldDefinition[],
  values: Record<string, string>,
): string {
  const lines = fields
    .map((field) => {
      const raw = (values[field.name] ?? "").trim();
      if (!raw) return null;
      const label = field.options?.find((option) => option.value === raw)?.label ?? raw;
      return `${field.label}: ${label}`;
    })
    .filter((line): line is string => line !== null);
  return [greeting, "", ...lines].join("\n");
}
