import type { ReactNode } from "react";

type FieldShellProps = {
  id: string;
  label: string;
  error?: string;
  hint?: string;
  optional?: string;
  className?: string;
  children: ReactNode;
};

export function FieldShell({ id, label, error, hint, optional, className = "", children }: FieldShellProps) {
  return (
    <div className={className}>
      <label htmlFor={id} className="mb-1.5 flex items-baseline gap-2 text-sm font-medium text-forest-950">
        {label}
        {optional ? <span className="text-xs font-medium text-muted">{optional}</span> : null}
      </label>
      {hint ? <p className="-mt-1 mb-2 text-sm text-muted">{hint}</p> : null}
      {children}
      {error ? (
        <p id={`${id}-error`} role="alert" className="mt-1.5 text-sm font-medium text-clay-500">
          {error}
        </p>
      ) : null}
    </div>
  );
}
