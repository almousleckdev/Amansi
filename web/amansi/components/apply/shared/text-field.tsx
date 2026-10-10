import type { InputHTMLAttributes, Ref } from "react";
import { CONTROL_BASE, CONTROL_INVALID, CONTROL_VALID } from "./control-classes";
import { FieldShell } from "./field-shell";

type TextFieldProps = Omit<InputHTMLAttributes<HTMLInputElement>, "id"> & {
  id: string;
  label: string;
  error?: string;
  hint?: string;
  optional?: string;
  shellClassName?: string;
  ref?: Ref<HTMLInputElement>;
};

export function TextField({ id, label, error, hint, optional, shellClassName, ref, className = "", ...input }: TextFieldProps) {
  return (
    <FieldShell id={id} label={label} error={error} hint={hint} optional={optional} className={shellClassName}>
      <input
        {...input}
        ref={ref}
        id={id}
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? `${id}-error` : undefined}
        className={`${CONTROL_BASE} ${error ? CONTROL_INVALID : CONTROL_VALID} ${className}`}
      />
    </FieldShell>
  );
}
