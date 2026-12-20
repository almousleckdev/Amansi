import type { Metadata } from "next";
import Image from "next/image";
import { FeatureSection } from "@/components/sections/feature-section";
import { Container } from "@/components/ui/container";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { PageHero } from "@/components/ui/page-hero";
import { Reveal } from "@/components/ui/reveal";
import { SectionHeading } from "@/components/ui/section-heading";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/about">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/about", dict.about.meta.title, dict.about.meta.description);
}

export default async function AboutPage({ params }: PageProps<"/[lang]/about">) {
  const { dict } = await resolvePage(params);
  const { about } = dict;
  return (
    <>
      <PageHero
        eyebrow={about.hero.eyebrow}
        title={about.hero.title}
        body={about.hero.body}
        visual={
          <ScreenPicture screen={SCREENS.customerAbout} alt={about.hero.imageAlt} sizes="(min-width: 1024px) 680px, 94vw" priority className="mx-auto max-w-[680px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      />
      <section className="py-20 sm:py-28">
        <Container className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeading title={about.story.title} />
          <div className="space-y-6 text-xl leading-relaxed text-forest-900">
            {about.story.paragraphs.map((paragraph) => (
              <Reveal key={paragraph}>
                <p>{paragraph}</p>
              </Reveal>
            ))}
          </div>
        </Container>
      </section>
      <FeatureSection title={about.values.title} items={about.values.items} columns={2} />
      <section className="bg-mist py-20 sm:py-28">
        <Container className="grid items-center gap-12 lg:grid-cols-2">
          <div className="rounded-[32px] bg-white p-10 ring-1 ring-line">
            <Image src="/brand/logo.png" alt="Naddina" width={677} height={369} className="mx-auto h-auto w-full max-w-md" />
          </div>
          <SectionHeading title={about.name.title} body={about.name.body} />
        </Container>
      </section>
    </>
  );
}
