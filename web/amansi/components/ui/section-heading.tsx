import type { ReactNode } from "react";
import { Eyebrow } from "./eyebrow";

type SectionHeadingProps = {
  eyebrow?: string;
  title: string;
  body?: ReactNode;
  tone?: "light" | "dark";
  className?: string;
};

export function SectionHeading({ eyebrow, title, body, tone = "dark", className = "" }: SectionHeadingProps) {
  const titleColor = tone === "dark" ? "text-forest-950" : "text-white";
  const bodyColor = tone === "dark" ? "text-muted" : "text-forest-100";
  return (
    <div className={`max-w-3xl ${className}`}>
      {eyebrow ? <Eyebrow tone={tone}>{eyebrow}</Eyebrow> : null}
      <h2 className={`text-3xl font-extrabold leading-[1.08] sm:text-5xl ${titleColor}`}>{title}</h2>
      {body ? <p className={`mt-5 text-lg leading-relaxed ${bodyColor}`}>{body}</p> : null}
    </div>
  );
}
