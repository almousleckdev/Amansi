import type { ReactNode } from "react";

type EyebrowProps = {
  children: ReactNode;
  tone?: "light" | "dark";
};

export function Eyebrow({ children, tone = "dark" }: EyebrowProps) {
  const color = tone === "dark" ? "text-forest-700" : "text-ochre-400";
  return (
    <p className={`mb-4 flex items-center gap-3 text-[13px] font-bold uppercase tracking-[0.16em] ${color}`}>
      <span aria-hidden className="h-[3px] w-8 rounded-full bg-current" />
      {children}
    </p>
  );
}
