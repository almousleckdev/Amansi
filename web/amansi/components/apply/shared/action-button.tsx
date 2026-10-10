import { Loader2 } from "lucide-react";
import type { ButtonHTMLAttributes, ReactNode } from "react";

type ActionButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  loading?: boolean;
  variant?: "primary" | "outline";
  children: ReactNode;
};

const VARIANTS = {
  primary: "bg-forest-900 text-white hover:bg-forest-700",
  outline: "border border-forest-900/25 text-forest-900 hover:border-forest-900 hover:bg-forest-900/5",
} as const;

export function ActionButton({ loading = false, variant = "primary", disabled, className = "", children, ...button }: ActionButtonProps) {
  return (
    <button
      {...button}
      disabled={disabled || loading}
      className={`inline-flex items-center justify-center gap-2 rounded-full px-5 py-2.5 text-sm font-semibold transition active:scale-[0.98] disabled:cursor-not-allowed disabled:opacity-50 ${VARIANTS[variant]} ${className}`}
    >
      {loading ? <Loader2 aria-hidden className="size-4 animate-spin" /> : null}
      {children}
    </button>
  );
}
