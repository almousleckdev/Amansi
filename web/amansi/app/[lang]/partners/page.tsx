import type { Metadata } from "next";
import { FeatureSection } from "@/components/sections/feature-section";
import { ProcessSection } from "@/components/sections/process-section";
import { RequirementsSection } from "@/components/sections/requirements-section";
import { ButtonLink } from "@/components/ui/button-link";
import { CtaBand } from "@/components/ui/cta-band";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { ShowcaseSection } from "@/components/sections/showcase-section";
import { PageHero } from "@/components/ui/page-hero";
import { StoreBadges } from "@/components/ui/store-badges";
import { SCREENS } from "@/lib/config/screens";
import { RIDER_APP_STORE_URL, RIDER_GOOGLE_PLAY_URL } from "@/lib/config/site";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/partners">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/partners", dict.partners.meta.title, dict.partners.meta.description);
}

export default async function PartnersPage({ params }: PageProps<"/[lang]/partners">) {
  const { lang, dict } = await resolvePage(params);
  const { partners } = dict;
  const applyHref = localizedPath(lang, "/apply/rider");
  return (
    <>
      <PageHero
        eyebrow={partners.hero.eyebrow}
        title={partners.hero.title}
        body={partners.hero.body}
        visual={
          <ScreenPicture screen={SCREENS.riderMap} alt={partners.hero.imageAlt} sizes="(min-width: 1024px) 700px, 94vw" priority className="mx-auto max-w-[700px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      >
        <ButtonLink href={applyHref} variant="ochre">
          {partners.cta.form}
        </ButtonLink>
        <StoreBadges common={dict.common} appStoreUrl={RIDER_APP_STORE_URL} googlePlayUrl={RIDER_GOOGLE_PLAY_URL} />
      </PageHero>
      <FeatureSection title={partners.features.title} items={partners.features.items} columns={2} />
      <ShowcaseSection
        title={partners.showcase.earnings.title}
        body={partners.showcase.earnings.body}
        reverse
        tone="ochre"
        visual={<ScreenPicture screen={SCREENS.riderEarnings} alt={partners.showcase.earnings.alt} sizes="(min-width: 1024px) 760px, 94vw" />}
      />
      <RequirementsSection title={partners.requirements.title} items={partners.requirements.items} note={partners.requirements.note} />
      <ProcessSection title={partners.process.title} items={partners.process.items} />
      <CtaBand title={partners.cta.title} body={partners.cta.body}>
        <ButtonLink href={applyHref} variant="ochre">
          {partners.cta.form}
        </ButtonLink>
      </CtaBand>
    </>
  );
}
