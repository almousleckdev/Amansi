import type { FormFieldDefinition } from "@/lib/forms/form-field-definition";

type FormInputProps = {
  field: FormFieldDefinition;
  value: string;
  error?: string;
  onChange: (value: string) => void;
};

const CONTROL =
  "w-full rounded-lg border bg-white px-3.5 py-2.5 text-[15px] text-ink outline-none transition placeholder:text-muted/60 focus:border-forest-700 focus:ring-2 focus:ring-forest-700/20";

export function FormInput({ field, value, error, onChange }: FormInputProps) {
  const id = `field-${field.name}`;
  const border = error ? "border-clay-500" : "border-line";
  const common = {
    id,
    name: field.name,
    value,
    required: field.required,
    "aria-invalid": error ? true : undefined,
    "aria-describedby": error ? `${id}-error` : undefined,
    className: `${CONTROL} ${border}`,
  } as const;

  return (
    <div className={field.type === "textarea" ? "sm:col-span-2" : ""}>
      <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-forest-950">
        {field.label}
      </label>
      {field.type === "select" ? (
        <select {...common} onChange={(event) => onChange(event.target.value)}>
          <option value="" />
          {field.options?.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>
      ) : field.type === "textarea" ? (
        <textarea {...common} rows={4} onChange={(event) => onChange(event.target.value)} />
      ) : (
        <input
          {...common}
          type={field.type}
          inputMode={field.type === "tel" ? "tel" : undefined}
          autoComplete={field.type === "tel" ? "tel" : field.type === "email" ? "email" : undefined}
          onChange={(event) => onChange(event.target.value)}
        />
      )}
      {error ? (
        <p id={`${id}-error`} className="mt-1.5 text-sm font-medium text-clay-500">
          {error}
        </p>
      ) : null}
    </div>
  );
}
