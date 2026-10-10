import { Container } from "@/components/ui/container";
import { Reveal } from "@/components/ui/reveal";
import { SectionHeading } from "@/components/ui/section-heading";
import type { LocalizedPage } from "@/lib/i18n/localized-page";
import { PriceCalculator } from "./price-calculator";

export function PricingSection({ lang, dict }: LocalizedPage) {
  const copy = dict.home.pricing;
  return (
    <section className="bg-mist py-24 sm:py-32">
      <Container>
        <div className="space-y-12">
          <SectionHeading eyebrow={copy.eyebrow} title={copy.title} body={copy.body} />
          <Reveal>
            <PriceCalculator lang={lang} copy={copy} />
          </Reveal>
        </div>
      </Container>
    </section>
  );
}
