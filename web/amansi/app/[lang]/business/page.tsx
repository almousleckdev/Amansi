import type { Metadata } from "next";
import { ScrollLaptop } from "@/components/business/scroll-laptop";
import { FeatureSection } from "@/components/sections/feature-section";
import { KeepBanner } from "@/components/sections/keep-banner";
import { ProcessSection } from "@/components/sections/process-section";
import { ButtonLink } from "@/components/ui/button-link";
import { CtaBand } from "@/components/ui/cta-band";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { PageHero } from "@/components/ui/page-hero";
import { SCREENS } from "@/lib/config/screens";
import { VENDOR_PANEL_URL } from "@/lib/config/site";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/business">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/business", dict.business.meta.title, dict.business.meta.description);
}

export default async function BusinessPage({ params }: PageProps<"/[lang]/business">) {
  const { lang, dict } = await resolvePage(params);
  const { business } = dict;
  const applyHref = localizedPath(lang, "/apply/vendor");
  return (
    <>
      <PageHero
        eyebrow={business.hero.eyebrow}
        title={business.hero.title}
        alignVisual
        body={business.hero.body}
        visual={
          <ScreenPicture screen={SCREENS.vendorDashboard} alt={business.hero.imageAlt} sizes="(min-width: 1024px) 840px, 96vw" priority className="w-full max-w-[860px] self-center drop-shadow-[0_25px_40px_rgba(0,0,0,0.35)] lg:absolute lg:inset-0 lg:h-full lg:w-full lg:max-w-none lg:object-contain lg:object-right" />
        }
      >
        <ButtonLink href={applyHref} variant="ochre">
          {business.cta.form}
        </ButtonLink>
        {VENDOR_PANEL_URL ? (
          <ButtonLink href={VENDOR_PANEL_URL} variant="outlineLight" external>
            {business.cta.panel}
          </ButtonLink>
        ) : null}
      </PageHero>
      <ScrollLaptop alt={business.showcase.alt} title={business.showcase.title} body={business.showcase.body} />
      <KeepBanner figure={business.keep.figure} title={business.keep.title} body={business.keep.body} />
      <FeatureSection title={business.features.title} items={business.features.items} />
      <ProcessSection title={business.process.title} items={business.process.items} />
      <CtaBand title={business.cta.title} body={business.cta.body}>
        <ButtonLink href={applyHref} variant="ochre">
          {business.cta.form}
        </ButtonLink>
      </CtaBand>
    </>
  );
}
