"use client";

import { useRef, type ClipboardEvent, type KeyboardEvent } from "react";
import { OTP_LENGTH } from "@/lib/validation/otp-code";

type OtpInputProps = {
  id: string;
  value: string;
  disabled?: boolean;
  invalid?: boolean;
  label: string;
  onChange: (value: string) => void;
  onComplete: (value: string) => void;
};

export function OtpInput({ id, value, disabled, invalid, label, onChange, onComplete }: OtpInputProps) {
  const inputs = useRef<(HTMLInputElement | null)[]>([]);
  const digits = Array.from({ length: OTP_LENGTH }, (_, index) => value[index] ?? "");

  function commit(next: string) {
    const clean = next.replace(/\D/g, "").slice(0, OTP_LENGTH);
    onChange(clean);
    if (clean.length === OTP_LENGTH) onComplete(clean);
    inputs.current[Math.min(clean.length, OTP_LENGTH - 1)]?.focus();
  }

  function onKeyDown(event: KeyboardEvent<HTMLInputElement>, index: number) {
    if (event.key === "Backspace" && !digits[index] && index > 0) {
      event.preventDefault();
      commit(value.slice(0, index - 1));
    }
  }

  function onPaste(event: ClipboardEvent<HTMLInputElement>) {
    event.preventDefault();
    commit(event.clipboardData.getData("text"));
  }

  return (
    <div role="group" aria-label={label} className="flex gap-2">
      {digits.map((digit, index) => (
        <input
          key={index}
          id={index === 0 ? id : undefined}
          ref={(element) => {
            inputs.current[index] = element;
          }}
          value={digit}
          disabled={disabled}
          inputMode="numeric"
          autoComplete={index === 0 ? "one-time-code" : "off"}
          maxLength={1}
          autoFocus={index === 0}
          aria-label={`${label} ${index + 1}`}
          aria-invalid={invalid ? true : undefined}
          onChange={(event) => commit(value.slice(0, index) + event.target.value)}
          onKeyDown={(event) => onKeyDown(event, index)}
          onPaste={onPaste}
          onFocus={(event) => event.target.select()}
          className={`size-11 rounded-lg border bg-white text-center font-display text-xl font-bold text-forest-950 outline-none transition focus:border-forest-700 focus:ring-2 focus:ring-forest-700/20 disabled:opacity-50 sm:size-12 ${invalid ? "border-clay-500" : "border-line"}`}
        />
      ))}
    </div>
  );
}
