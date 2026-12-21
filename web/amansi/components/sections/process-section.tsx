import { Container } from "@/components/ui/container";
import type { FeatureItem } from "@/components/ui/feature-item";
import { SectionHeading } from "@/components/ui/section-heading";
import { StepList } from "@/components/ui/step-list";
import { Reveal } from "@/components/ui/reveal";

type ProcessSectionProps = {
  title: string;
  items: FeatureItem[];
};

export function ProcessSection({ title, items }: ProcessSectionProps) {
  return (
    <section className="bg-forest-900 py-20 text-white sm:py-28">
      <Container>
        <Reveal>
          <SectionHeading title={title} tone="light" />
        </Reveal>
        <StepList items={items} tone="light" />
      </Container>
    </section>
  );
}
