import type { ReactNode } from "react";
import { Container } from "./container";

type InfoSplitProps = {
  aside: ReactNode;
  children: ReactNode;
};

export function InfoSplit({ aside, children }: InfoSplitProps) {
  return (
    <section className="py-16 sm:py-24">
      <Container className="grid items-start gap-12 lg:grid-cols-[0.55fr_1.45fr]">
        <div className="lg:sticky lg:top-28">{aside}</div>
        <div>{children}</div>
      </Container>
    </section>
  );
}
