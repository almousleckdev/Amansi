import type { ReactNode } from "react";
import { Container } from "./container";
import { Reveal } from "./reveal";

type InfoSplitProps = {
  aside: ReactNode;
  children: ReactNode;
};

export function InfoSplit({ aside, children }: InfoSplitProps) {
  return (
    <section className="py-16 sm:py-24">
      <Container className="grid items-start gap-12 lg:grid-cols-[0.55fr_1.45fr]">
        <Reveal from="left" className="lg:sticky lg:top-28">
          {aside}
        </Reveal>
        <Reveal delay={120}>{children}</Reveal>
      </Container>
    </section>
  );
}
