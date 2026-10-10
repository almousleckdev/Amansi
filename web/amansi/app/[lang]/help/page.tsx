import type { Metadata } from "next";
import { Container } from "@/components/ui/container";
import { ButtonLink } from "@/components/ui/button-link";
import { FaqGroup } from "@/components/ui/faq-group";
import { PageHero } from "@/components/ui/page-hero";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/help">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/help", dict.help.meta.title, dict.help.meta.description);
}

export default async function HelpPage({ params }: PageProps<"/[lang]/help">) {
  const { lang, dict } = await resolvePage(params);
  const { help } = dict;
  const structured = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: help.groups.flatMap((group) =>
      group.items.map((item) => ({
        "@type": "Question",
        name: item.q,
        acceptedAnswer: { "@type": "Answer", text: item.a },
      })),
    ),
  };
  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(structured) }} />
      <PageHero eyebrow={help.hero.eyebrow} title={help.hero.title} body={help.hero.body} />
      <Container className="max-w-4xl py-14 sm:py-20">
        {help.groups.map((group) => (
          <FaqGroup key={group.title} title={group.title} items={group.items} />
        ))}
        <div className="mt-10 rounded-3xl bg-mist p-8">
          <h2 className="text-2xl font-extrabold text-forest-950">{help.stillStuck.title}</h2>
          <p className="mt-2 text-muted">{help.stillStuck.body}</p>
          <ButtonLink href={localizedPath(lang, "/contact")} className="mt-6">
            {dict.common.contactUs}
          </ButtonLink>
        </div>
      </Container>
    </>
  );
}
