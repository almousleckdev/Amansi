import Link from "next/link";
import type { ReactNode } from "react";
import type { ButtonVariant } from "./button-variant";

const BASE =
  "inline-flex items-center justify-center gap-2 rounded-full px-5 py-2.5 text-sm font-semibold transition duration-200 active:scale-[0.98]";

const VARIANTS: Record<ButtonVariant, string> = {
  ochre: "bg-ochre-500 text-forest-950 hover:bg-ochre-400",
  forest: "bg-forest-900 text-white hover:bg-forest-700",
  outline: "border border-forest-900/25 text-forest-900 hover:border-forest-900 hover:bg-forest-900/5",
  outlineLight: "border border-white/35 text-white hover:border-white hover:bg-white/10",
};

type ButtonLinkProps = {
  href: string;
  variant?: ButtonVariant;
  external?: boolean;
  children: ReactNode;
  className?: string;
};

export function ButtonLink({ href, variant = "forest", external = false, children, className = "" }: ButtonLinkProps) {
  const classes = `${BASE} ${VARIANTS[variant]} ${className}`;
  if (external) {
    return (
      <a href={href} className={classes} target="_blank" rel="noopener noreferrer">
        {children}
      </a>
    );
  }
  return (
    <Link href={href} className={classes}>
      {children}
    </Link>
  );
}
