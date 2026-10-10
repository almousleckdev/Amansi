import { Container } from "@/components/ui/container";
import { SectionHeading } from "@/components/ui/section-heading";
import { StepList } from "@/components/ui/step-list";
import type { Dictionary } from "@/lib/i18n/dictionary";

export function StepsSection({ copy }: { copy: Dictionary["home"]["steps"] }) {
  return (
    <section className="py-24 sm:py-32">
      <Container>
        <SectionHeading eyebrow={copy.eyebrow} title={copy.title} />
        <StepList items={copy.items} />
      </Container>
    </section>
  );
}
