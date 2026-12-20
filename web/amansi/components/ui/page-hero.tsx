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
  const layout = visual
    ? `grid gap-8 ${alignVisual ? "items-stretch lg:grid-cols-[0.8fr_1.2fr]" : "items-center lg:grid-cols-[0.85fr_1.15fr]"}`
    : "flex flex-col justify-center";
  const bleed = visual && !alignVisual;
  const spacing = bleed ? "pt-16 sm:pt-20" : "pb-24 pt-16 sm:pb-32 sm:pt-20";
  return (
    <section className="relative flex min-h-[calc(100svh-72px)] flex-col overflow-hidden bg-forest-900 text-white">
      <BogolanBand className="absolute inset-x-0 bottom-0 z-10 text-white/[0.07]" height={40} />
      <div aria-hidden className="absolute -right-40 -top-40 size-[560px] animate-drift-slow rounded-full bg-forest-700/40 blur-3xl" />
      <Container className={`relative flex-1 ${layout} ${spacing}`}>
        <div className={`max-w-3xl ${bleed ? "pb-6 lg:pb-36" : ""}`}>
          <div className="animate-rise">
            <Eyebrow tone="light">{eyebrow}</Eyebrow>
          </div>
          <h1 className="animate-rise text-[2.6rem] font-extrabold leading-[1.03] [animation-delay:120ms] sm:text-7xl">{title}</h1>
          <p className="mt-6 max-w-2xl animate-rise text-lg leading-relaxed text-forest-100 [animation-delay:240ms] sm:text-xl">{body}</p>
          {children ? <div className="mt-9 flex animate-rise flex-wrap gap-3 [animation-delay:360ms]">{children}</div> : null}
        </div>
        {visual ? <div className={`animate-rise-zoom [animation-delay:300ms] ${alignVisual ? "relative flex lg:justify-end xl:-mr-14" : "self-end lg:-mr-10"}`}>{visual}</div> : null}
      </Container>
    </section>
  );
}
