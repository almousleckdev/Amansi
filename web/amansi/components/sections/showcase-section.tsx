import type { ReactNode } from "react";
import { Container } from "@/components/ui/container";
import { Parallax } from "@/components/ui/parallax";
import { Reveal } from "@/components/ui/reveal";

type ShowcaseSectionProps = {
  title: string;
  body: string;
  visual: ReactNode;
  reverse?: boolean;
  tone?: "paper" | "mist" | "ochre";
  extra?: ReactNode;
};

const TONES = {
  paper: "bg-paper",
  mist: "bg-mist",
  ochre: "bg-ochre-100",
} as const;

export function ShowcaseSection({ title, body, visual, reverse = false, tone = "paper", extra }: ShowcaseSectionProps) {
  return (
    <section className={`${TONES[tone]} overflow-hidden py-20 sm:py-28`}>
      <Container className={`grid items-center gap-12 lg:gap-16 ${reverse ? "lg:grid-cols-[1.2fr_0.8fr]" : "lg:grid-cols-[0.8fr_1.2fr]"}`}>
        <Reveal from={reverse ? "right" : "left"} className={reverse ? "lg:order-2" : ""}>
          <h2 className="text-3xl font-extrabold leading-[1.08] text-forest-950 sm:text-5xl">{title}</h2>
          <p className="mt-5 max-w-xl text-lg leading-relaxed text-muted">{body}</p>
          {extra ? <div className="mt-8">{extra}</div> : null}
        </Reveal>
        <Reveal from="zoom" delay={120} className={reverse ? "lg:order-1" : ""}>
          <Parallax speed={0.07} className="mx-auto max-w-[680px]">
            {visual}
          </Parallax>
        </Reveal>
      </Container>
    </section>
  );
}
