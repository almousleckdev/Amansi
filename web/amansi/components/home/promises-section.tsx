import { Container } from "@/components/ui/container";
import { FeatureGrid } from "@/components/ui/feature-grid";
import { SectionHeading } from "@/components/ui/section-heading";
import type { Dictionary } from "@/lib/i18n/dictionary";

export function PromisesSection({ copy }: { copy: Dictionary["home"]["promises"] }) {
  return (
    <section className="pb-24 sm:pb-32">
      <Container>
        <SectionHeading eyebrow={copy.eyebrow} title={copy.title} />
        <FeatureGrid items={copy.items} />
      </Container>
    </section>
  );
}
