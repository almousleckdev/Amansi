import type { Ref, SelectHTMLAttributes } from "react";
import { CONTROL_BASE, CONTROL_INVALID, CONTROL_VALID } from "./control-classes";
import { FieldShell } from "./field-shell";
import type { SelectOption } from "./select-option";

type SelectFieldProps = Omit<SelectHTMLAttributes<HTMLSelectElement>, "id"> & {
  id: string;
  label: string;
  placeholder: string;
  options: SelectOption[];
  error?: string;
  hint?: string;
  shellClassName?: string;
  ref?: Ref<HTMLSelectElement>;
};

export function SelectField({ id, label, placeholder, options, error, hint, shellClassName, ref, ...select }: SelectFieldProps) {
  return (
    <FieldShell id={id} label={label} error={error} hint={hint} className={shellClassName}>
      <select
        {...select}
        ref={ref}
        id={id}
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? `${id}-error` : undefined}
        className={`${CONTROL_BASE} ${error ? CONTROL_INVALID : CONTROL_VALID}`}
      >
        <option value="">{placeholder}</option>
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </FieldShell>
  );
}
