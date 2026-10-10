import type { ReactNode } from "react";
import { BogolanBand } from "./bogolan-band";
import { Container } from "./container";
import { Eyebrow } from "./eyebrow";

type PageHeroProps = {
  eyebrow: string;
  title: string;
  body: string;
  children?: ReactNode;
  visual?: ReactNode;
  alignVisual?: boolean;
};

export function PageHero({ eyebrow, title, body, children, visual, alignVisual = false }: PageHeroProps) {
  const layout = visual ? `grid gap-8 ${alignVisual ? "items-stretch lg:grid-cols-[0.8fr_1.2fr]" : "items-center lg:grid-cols-[0.85fr_1.15fr]"}` : "";
  const bleed = visual && !alignVisual;
  const spacing = bleed ? "pt-20 sm:pt-28" : "pb-24 pt-20 sm:pb-32 sm:pt-28";
  return (
    <section className="relative overflow-hidden bg-forest-900 text-white">
      <BogolanBand className="absolute inset-x-0 bottom-0 z-10 text-white/[0.07]" height={40} />
      <div aria-hidden className="absolute -right-40 -top-40 size-[560px] rounded-full bg-forest-700/40 blur-3xl" />
      <Container className={`relative ${layout} ${spacing}`}>
        <div className={`max-w-3xl animate-rise ${bleed ? "pb-6 lg:pb-36" : ""}`}>
          <Eyebrow tone="light">{eyebrow}</Eyebrow>
          <h1 className="text-[2.6rem] font-extrabold leading-[1.03] sm:text-7xl">{title}</h1>
          <p className="mt-6 max-w-2xl text-lg leading-relaxed text-forest-100 sm:text-xl">{body}</p>
          {children ? <div className="mt-9 flex flex-wrap gap-3">{children}</div> : null}
        </div>
        {visual ? <div className={`animate-rise [animation-delay:150ms] ${alignVisual ? "relative flex lg:justify-end xl:-mr-14" : "self-end lg:-mr-10"}`}>{visual}</div> : null}
      </Container>
    </section>
  );
}
