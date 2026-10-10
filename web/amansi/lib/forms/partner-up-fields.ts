import type { Dictionary } from "@/lib/i18n/dictionary";
import type { FormFieldDefinition } from "./form-field-definition";

export function partnerUpFields(form: Dictionary["partnerUp"]["form"]): FormFieldDefinition[] {
  return [
    { name: "organisation", label: form.organisation, type: "text", required: true },
    { name: "name", label: form.name, type: "text", required: true },
    { name: "role", label: form.role, type: "text", required: false },
    { name: "email", label: form.email, type: "email", required: true },
    { name: "phone", label: form.phone, type: "tel", required: false },
    {
      name: "type",
      label: form.type,
      type: "select",
      required: true,
      options: Object.entries(form.types).map(([value, label]) => ({ value, label })),
    },
    { name: "message", label: form.message, type: "textarea", required: true },
  ];
}
