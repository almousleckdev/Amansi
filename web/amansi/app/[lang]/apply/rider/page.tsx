import type { Metadata } from "next";
import { Check } from "lucide-react";
import { RiderApplication } from "@/components/apply/rider/rider-application";
import { Eyebrow } from "@/components/ui/eyebrow";
import { InfoSplit } from "@/components/ui/info-split";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { PageHero } from "@/components/ui/page-hero";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/apply/rider">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/apply/rider", dict.apply.rider.meta.title, dict.apply.rider.meta.description);
}

export default async function RiderApplyPage({ params }: PageProps<"/[lang]/apply/rider">) {
  const { lang, dict } = await resolvePage(params);
  const { apply } = dict;
  return (
    <>
      <PageHero
        eyebrow={apply.rider.eyebrow}
        title={apply.rider.title}
        body={apply.rider.body}
        visual={
          <ScreenPicture screen={SCREENS.riderMap} alt={apply.rider.imageAlt} sizes="(min-width: 1024px) 680px, 94vw" priority className="mx-auto max-w-[620px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      />
      <InfoSplit
        aside={
          <>
            <Eyebrow>{dict.partners.requirements.title}</Eyebrow>
            <ul className="space-y-3">
              {dict.partners.requirements.items.map((item) => (
                <li key={item} className="flex items-start gap-3 rounded-2xl bg-mist p-5 font-medium text-forest-950">
                  <Check aria-hidden className="mt-0.5 size-5 shrink-0 text-forest-700" strokeWidth={3} />
                  {item}
                </li>
              ))}
            </ul>
            <p className="mt-4 text-sm text-muted">{dict.partners.requirements.note}</p>
          </>
        }
      >
        <div>
          <RiderApplication lang={lang} copy={dict.application} />
        </div>
      </InfoSplit>
    </>
  );
}
