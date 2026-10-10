import type { Dictionary } from "@/lib/i18n/dictionary";
import type { FormFieldDefinition } from "./form-field-definition";

export function contactFields(form: Dictionary["contact"]["form"]): FormFieldDefinition[] {
  return [
    { name: "name", label: form.name, type: "text", required: true },
    { name: "email", label: form.email, type: "email", required: true },
    { name: "phone", label: form.phone, type: "tel", required: false },
    {
      name: "topic",
      label: form.topic,
      type: "select",
      required: true,
      options: Object.entries(form.topics).map(([value, label]) => ({ value, label })),
    },
    { name: "message", label: form.message, type: "textarea", required: true },
  ];
}
