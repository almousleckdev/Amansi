"use client";

import { Eye, EyeOff } from "lucide-react";
import { useState, type InputHTMLAttributes, type Ref } from "react";
import { CONTROL_BASE, CONTROL_INVALID, CONTROL_VALID } from "./control-classes";
import { FieldShell } from "./field-shell";

type PasswordFieldProps = Omit<InputHTMLAttributes<HTMLInputElement>, "id" | "type"> & {
  id: string;
  label: string;
  showLabel: string;
  hideLabel: string;
  error?: string;
  shellClassName?: string;
  ref?: Ref<HTMLInputElement>;
};

export function PasswordField({ id, label, showLabel, hideLabel, error, shellClassName, ref, ...input }: PasswordFieldProps) {
  const [visible, setVisible] = useState(false);
  return (
    <FieldShell id={id} label={label} error={error} className={shellClassName}>
      <div className="relative">
        <input
          {...input}
          ref={ref}
          id={id}
          type={visible ? "text" : "password"}
          autoComplete="new-password"
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? `${id}-error` : undefined}
          className={`${CONTROL_BASE} pr-12 ${error ? CONTROL_INVALID : CONTROL_VALID}`}
        />
        <button
          type="button"
          onClick={() => setVisible((value) => !value)}
          aria-label={visible ? hideLabel : showLabel}
          className="absolute right-3 top-1/2 -translate-y-1/2 rounded-full p-1.5 text-muted transition hover:text-forest-950"
        >
          {visible ? <EyeOff aria-hidden className="size-5" /> : <Eye aria-hidden className="size-5" />}
        </button>
      </div>
    </FieldShell>
  );
}
