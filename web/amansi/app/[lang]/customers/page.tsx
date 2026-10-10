import type { Metadata } from "next";
import { FeatureSection } from "@/components/sections/feature-section";
import { AppWaitlistSection } from "@/components/sections/app-waitlist-section";
import { PricingSection } from "@/components/home/pricing-section";
import { StepsSection } from "@/components/home/steps-section";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { ShowcaseSection } from "@/components/sections/showcase-section";
import { PageHero } from "@/components/ui/page-hero";
import { StoreBadges } from "@/components/ui/store-badges";
import { SCREENS } from "@/lib/config/screens";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/customers">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/customers", dict.customers.meta.title, dict.customers.meta.description);
}

export default async function CustomersPage({ params }: PageProps<"/[lang]/customers">) {
  const page = await resolvePage(params);
  const { customers } = page.dict;
  return (
    <>
      <PageHero
        eyebrow={customers.hero.eyebrow}
        title={customers.hero.title}
        body={customers.hero.body}
        visual={
          <ScreenPicture screen={SCREENS.customerMenu} alt={customers.hero.imageAlt} sizes="(min-width: 1024px) 760px, 94vw" priority className="mx-auto max-w-[760px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      >
        <StoreBadges common={page.dict.common} />
      </PageHero>
      <ShowcaseSection
        title={customers.showcase.tracking.title}
        body={customers.showcase.tracking.body}
        tone="mist"
        visual={<ScreenPicture screen={SCREENS.customerTracking} alt={customers.showcase.tracking.alt} sizes="(min-width: 1024px) 760px, 94vw" />}
      />
      <FeatureSection title={customers.features.title} items={customers.features.items} />
      <ShowcaseSection
        title={customers.showcase.chat.title}
        body={customers.showcase.chat.body}
        reverse
        tone="ochre"
        visual={<ScreenPicture screen={SCREENS.customerChat} alt={customers.showcase.chat.alt} sizes="(min-width: 1024px) 480px, 80vw" className="mx-auto max-w-[400px]" />}
      />
      <PricingSection {...page} />
      <StepsSection copy={page.dict.home.steps} />
      <AppWaitlistSection title={customers.download.title} body={customers.download.body} common={page.dict.common} />
    </>
  );
}
