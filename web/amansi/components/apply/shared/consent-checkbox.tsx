import type { ReactNode } from "react";

type ConsentCheckboxProps = {
  id: string;
  checked: boolean;
  onChange: (checked: boolean) => void;
  children: ReactNode;
  invalid?: boolean;
};

export function ConsentCheckbox({ id, checked, onChange, children, invalid }: ConsentCheckboxProps) {
  return (
    <label htmlFor={id} className={`flex cursor-pointer items-start gap-3 rounded-lg p-1 text-sm leading-snug text-forest-950 ${invalid ? "ring-1 ring-clay-500" : ""}`}>
      <input
        id={id}
        type="checkbox"
        checked={checked}
        onChange={(event) => onChange(event.target.checked)}
        className="mt-0.5 size-4 shrink-0 accent-forest-900"
      />
      <span>{children}</span>
    </label>
  );
}
