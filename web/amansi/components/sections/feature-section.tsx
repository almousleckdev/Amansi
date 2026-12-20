import { Container } from "@/components/ui/container";
import { FeatureGrid } from "@/components/ui/feature-grid";
import type { FeatureItem } from "@/components/ui/feature-item";
import { SectionHeading } from "@/components/ui/section-heading";
import { Reveal } from "@/components/ui/reveal";

type FeatureSectionProps = {
  title: string;
  items: FeatureItem[];
  columns?: 2 | 3;
};

export function FeatureSection({ title, items, columns }: FeatureSectionProps) {
  return (
    <section className="py-20 sm:py-28">
      <Container>
        <Reveal>
          <SectionHeading title={title} />
        </Reveal>
        <FeatureGrid items={items} columns={columns} />
      </Container>
    </section>
  );
}
