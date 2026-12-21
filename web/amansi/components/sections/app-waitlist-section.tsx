import { Container } from "@/components/ui/container";
import { StoreBadges } from "@/components/ui/store-badges";
import { WhatsappGlyph } from "@/components/layout/whatsapp-glyph";
import { WHATSAPP_NUMBER } from "@/lib/config/contact";
import type { Dictionary } from "@/lib/i18n/dictionary";
import { Reveal } from "@/components/ui/reveal";

type AppWaitlistSectionProps = {
  title: string;
  body: string;
  common: Dictionary["common"];
};

export function AppWaitlistSection({ title, body, common }: AppWaitlistSectionProps) {
  const href = `https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(common.whatsappGreeting)}`;
  return (
    <section className="bg-ochre-100 py-20 sm:py-24">
      <Container className="grid items-center gap-10 lg:grid-cols-[1.2fr_1fr]">
        <Reveal from="left">
          <h2 className="text-3xl font-extrabold text-forest-950 sm:text-5xl">{title}</h2>
          <p className="mt-5 max-w-xl text-lg text-forest-900/80">{body}</p>
          <a
            href={href}
            target="_blank"
            rel="noopener noreferrer"
            className="mt-7 inline-flex items-center gap-2.5 rounded-full bg-[#1ebe5a] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[#19a84f]"
          >
            <WhatsappGlyph className="size-5" />
            {common.chatWhatsapp}
          </a>
        </Reveal>
        <Reveal from="right" delay={120} className="lg:justify-self-end">
          <StoreBadges common={common} tone="light" />
        </Reveal>
      </Container>
    </section>
  );
}
