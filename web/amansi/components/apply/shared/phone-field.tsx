"use client";

import { MALI_COUNTRY_CODE, MALI_LOCAL_NUMBER_LENGTH } from "@/lib/validation/phone-number";
import { CONTROL_INVALID, CONTROL_VALID } from "./control-classes";
import { FieldShell } from "./field-shell";

type PhoneFieldProps = {
  id: string;
  label: string;
  value: string;
  placeholder: string;
  error?: string;
  autoFocus?: boolean;
  disabled?: boolean;
  shellClassName?: string;
  onChange: (fullValue: string) => void;
  onBlur?: () => void;
};

function toLocalDigits(fullValue: string): string {
  const withoutPrefix = fullValue.startsWith(MALI_COUNTRY_CODE) ? fullValue.slice(MALI_COUNTRY_CODE.length) : fullValue.replace(/^\+/, "");
  return withoutPrefix.replace(/\D/g, "");
}

export function PhoneField({ id, label, value, placeholder, error, autoFocus, disabled, shellClassName, onChange, onBlur }: PhoneFieldProps) {
  return (
    <FieldShell id={id} label={label} error={error} className={shellClassName}>
      <div
        className={`flex items-center overflow-hidden rounded-lg border bg-white transition focus-within:border-forest-700 focus-within:ring-2 focus-within:ring-forest-700/20 ${error ? CONTROL_INVALID : CONTROL_VALID}`}
      >
        <span className="flex shrink-0 items-center gap-2 self-stretch border-r border-line bg-mist px-3 text-[15px] font-medium text-forest-900">
          <span aria-hidden>🇲🇱</span>
          {MALI_COUNTRY_CODE}
        </span>
        <input
          id={id}
          type="tel"
          inputMode="numeric"
          autoComplete="tel-national"
          autoFocus={autoFocus}
          disabled={disabled}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? `${id}-error` : undefined}
          value={toLocalDigits(value)}
          placeholder={placeholder}
          onBlur={onBlur}
          onChange={(event) => {
            const digits = event.target.value.replace(/\D/g, "").slice(0, MALI_LOCAL_NUMBER_LENGTH);
            onChange(`${MALI_COUNTRY_CODE}${digits}`);
          }}
          className="min-w-0 flex-1 bg-transparent px-3.5 py-2.5 text-[15px] tracking-wide text-ink outline-none placeholder:text-muted/60 disabled:opacity-50"
        />
      </div>
    </FieldShell>
  );
}
