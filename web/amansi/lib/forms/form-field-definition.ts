export type FormFieldDefinition = {
  name: string;
  label: string;
  type: "text" | "tel" | "email" | "select" | "textarea";
  required: boolean;
  options?: { value: string; label: string }[];
};
