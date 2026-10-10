import { Container } from "@/components/ui/container";
import { Reveal } from "@/components/ui/reveal";

type KeepBannerProps = {
  figure: string;
  title: string;
  body: string;
};

export function KeepBanner({ figure, title, body }: KeepBannerProps) {
  return (
    <section className="bg-ochre-500 text-forest-950">
      <Container className="grid items-center gap-8 py-16 sm:py-20 lg:grid-cols-[auto_1fr] lg:gap-16">
        <Reveal>
          <p className="font-display text-[5.5rem] font-extrabold leading-none sm:text-[9rem]">{figure}</p>
        </Reveal>
        <Reveal delay={120}>
          <h2 className="text-3xl font-extrabold sm:text-5xl">{title}</h2>
          <p className="mt-4 max-w-2xl text-lg text-forest-950/80">{body}</p>
        </Reveal>
      </Container>
    </section>
  );
}
