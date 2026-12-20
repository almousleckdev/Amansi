import type { Metadata } from "next";
import { ArrowRight, Bike, Store } from "lucide-react";
import Link from "next/link";
import { Container } from "@/components/ui/container";
import { Reveal } from "@/components/ui/reveal";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { PageHero } from "@/components/ui/page-hero";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/apply">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/apply", dict.apply.meta.title, dict.apply.meta.description);
}

export default async function ApplyPage({ params }: PageProps<"/[lang]/apply">) {
  const { lang, dict } = await resolvePage(params);
  const { hub } = dict.apply;
  const cards = [
    {
      href: localizedPath(lang, "/apply/vendor"),
      icon: Store,
      copy: hub.vendor,
      tone: "bg-forest-100 hover:bg-forest-200",
    },
    {
      href: localizedPath(lang, "/apply/rider"),
      icon: Bike,
      copy: hub.rider,
      tone: "bg-ochre-100 hover:bg-ochre-500/40",
    },
  ];
  return (
    <>
      <PageHero
        eyebrow={hub.eyebrow}
        title={hub.title}
        body={dict.meta.description}
        visual={
          <ScreenPicture screen={SCREENS.customerApply} alt={hub.imageAlt} sizes="(min-width: 1024px) 680px, 94vw" priority className="mx-auto max-w-[680px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      />
      <Container className="grid gap-5 py-16 sm:py-24 md:grid-cols-2">
        {cards.map(({ href, icon: Icon, copy, tone }, index) => (
          <Reveal key={href} delay={index * 120} from="zoom" className="h-full">
            <Link href={href} className={`group flex h-full min-h-[280px] flex-col justify-between rounded-[28px] p-8 transition hover:-translate-y-1 ${tone}`}>
              <div>
                <Icon aria-hidden className="size-10 text-forest-900" strokeWidth={1.6} />
                <h2 className="mt-8 text-3xl font-extrabold text-forest-950">{copy.title}</h2>
                <p className="mt-3 text-lg text-forest-900/80">{copy.body}</p>
              </div>
              <span className="mt-8 inline-flex items-center gap-2 font-bold text-forest-950">
                {copy.cta}
                <ArrowRight aria-hidden className="size-5 transition group-hover:translate-x-1" />
              </span>
            </Link>
          </Reveal>
        ))}
      </Container>
    </>
  );
}
