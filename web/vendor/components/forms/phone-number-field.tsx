"use client";

import { cn } from "@/lib/utils";

const MALI_COUNTRY_CODE = "+223";
const MALI_LOCAL_NUMBER_LENGTH = 8;

function toLocalDigits(fullValue: string): string {
  const digitsOnly = fullValue.startsWith(MALI_COUNTRY_CODE)
    ? fullValue.slice(MALI_COUNTRY_CODE.length)
    : fullValue.replace(/^\+/, "");
  return digitsOnly.replace(/\D/g, "");
}

type PhoneNumberFieldProps = {
  id: string;
  value: string;
  onChange: (fullE164Value: string) => void;
  onBlur?: () => void;
  autoFocus?: boolean;
  ariaInvalid?: boolean;
  disabled?: boolean;
  className?: string;
};

export function PhoneNumberField({
  id,
  value,
  onChange,
  onBlur,
  autoFocus,
  ariaInvalid,
  disabled,
  className,
}: PhoneNumberFieldProps) {
  const localDigits = toLocalDigits(value ?? "");

  return (
    <div
      className={cn(
        "flex h-8 items-center overflow-hidden rounded-lg border border-input bg-transparent transition-colors focus-within:border-ring focus-within:ring-3 focus-within:ring-ring/50",
        ariaInvalid && "border-destructive",
        className,
      )}
    >
      <span className="flex h-full shrink-0 items-center gap-1 border-r bg-muted/60 px-2.5 text-base text-muted-foreground md:text-sm">
        <span aria-hidden="true">🇲🇱</span>
        {MALI_COUNTRY_CODE}
      </span>
      <input
        id={id}
        type="tel"
        inputMode="numeric"
        autoComplete="tel-national"
        autoFocus={autoFocus}
        disabled={disabled}
        aria-invalid={ariaInvalid}
        value={localDigits}
        onChange={(event) => {
          const digits = event.target.value.replace(/\D/g, "").slice(0, MALI_LOCAL_NUMBER_LENGTH);
          onChange(`${MALI_COUNTRY_CODE}${digits}`);
        }}
        onBlur={onBlur}
        placeholder="70 00 00 00"
        className="h-full min-w-0 flex-1 bg-transparent px-2.5 py-1 text-base outline-none placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50 md:text-sm"
      />
    </div>
  );
}
