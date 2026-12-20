import type { Metadata } from "next";
import { VendorApplication } from "@/components/apply/vendor/vendor-application";
import { ButtonLink } from "@/components/ui/button-link";
import { Eyebrow } from "@/components/ui/eyebrow";
import { InfoSplit } from "@/components/ui/info-split";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { PageHero } from "@/components/ui/page-hero";
import { VENDOR_PANEL_URL } from "@/lib/config/site";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/apply/vendor">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/apply/vendor", dict.apply.vendor.meta.title, dict.apply.vendor.meta.description);
}

export default async function VendorApplyPage({ params }: PageProps<"/[lang]/apply/vendor">) {
  const { lang, dict } = await resolvePage(params);
  const { apply } = dict;
  return (
    <>
      <PageHero
        eyebrow={apply.vendor.eyebrow}
        title={apply.vendor.title}
        body={apply.vendor.body}
        visual={
          <ScreenPicture screen={SCREENS.vendorLaptop} alt={apply.vendor.imageAlt} sizes="(min-width: 1024px) 680px, 94vw" priority className="mx-auto max-w-[760px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      >
        {VENDOR_PANEL_URL ? (
          <ButtonLink href={VENDOR_PANEL_URL} variant="outlineLight" external>
            {apply.vendor.panelCta}
          </ButtonLink>
        ) : null}
      </PageHero>
      <InfoSplit
        aside={
          <>
            <Eyebrow>{dict.nav.business}</Eyebrow>
            <ul className="space-y-3 text-lg text-forest-900">
              {dict.business.process.items.map((item) => (
                <li key={item.title} className="rounded-2xl bg-mist p-5">
                  <span className="font-bold">{item.title}</span>
                  <span className="mt-1 block text-base text-muted">{item.body}</span>
                </li>
              ))}
            </ul>
          </>
        }
      >
        <div>
          <VendorApplication lang={lang} copy={dict.application} />
        </div>
      </InfoSplit>
    </>
  );
}
