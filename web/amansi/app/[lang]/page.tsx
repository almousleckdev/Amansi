import type { Metadata } from "next";
import { AudiencePaths } from "@/components/home/audience-paths";
import { HomeHero } from "@/components/home/home-hero";
import { PricingSection } from "@/components/home/pricing-section";
import { PromisesSection } from "@/components/home/promises-section";
import { StepsSection } from "@/components/home/steps-section";
import { ButtonLink } from "@/components/ui/button-link";
import { CtaBand } from "@/components/ui/cta-band";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return {
    ...pageMetadata(lang, "", `Naddina · ${dict.meta.tagline}`, dict.meta.description),
    title: { absolute: `Naddina · ${dict.meta.tagline}` },
  };
}

export default async function HomePage({ params }: PageProps<"/[lang]">) {
  const page = await resolvePage(params);
  const { cta } = page.dict.home;
  return (
    <>
      <HomeHero {...page} />
      <AudiencePaths {...page} />
      <PricingSection {...page} />
      <StepsSection copy={page.dict.home.steps} />
      <PromisesSection copy={page.dict.home.promises} />
      <CtaBand title={cta.title} body={cta.body}>
        <ButtonLink href={localizedPath(page.lang, "/apply/vendor")} variant="ochre">
          {cta.restaurant}
        </ButtonLink>
        <ButtonLink href={localizedPath(page.lang, "/apply/rider")} variant="outlineLight">
          {cta.rider}
        </ButtonLink>
      </CtaBand>
    </>
  );
}
