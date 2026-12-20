import type { ReactNode } from "react";
import { BogolanBand } from "./bogolan-band";
import { Container } from "./container";
import { Reveal } from "./reveal";

type CtaBandProps = {
  title: string;
  body: string;
  children: ReactNode;
};

export function CtaBand({ title, body, children }: CtaBandProps) {
  return (
    <section className="relative overflow-hidden bg-forest-950 text-white">
      <BogolanBand className="text-ochre-500/20" height={40} />
      <Container className="py-20 sm:py-28">
        <div className="grid items-end gap-10 lg:grid-cols-[1.4fr_1fr]">
          <Reveal from="left">
            <h2 className="text-4xl font-extrabold leading-[1.05] sm:text-6xl">{title}</h2>
            <p className="mt-6 max-w-xl text-lg text-forest-100">{body}</p>
          </Reveal>
          <Reveal from="right" delay={120} className="flex flex-wrap gap-3 lg:justify-end">
            {children}
          </Reveal>
        </div>
      </Container>
    </section>
  );
}
