import type { Metadata } from "next";
import { Mail, Phone } from "lucide-react";
import { FormSection } from "@/components/forms/form-section";
import { MessageForm } from "@/components/forms/message-form";
import { WhatsappGlyph } from "@/components/layout/whatsapp-glyph";
import { ContactChannel } from "@/components/sections/contact-channel";
import { Container } from "@/components/ui/container";
import { Reveal } from "@/components/ui/reveal";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { PageHero } from "@/components/ui/page-hero";
import { CONTACT_EMAIL, CONTACT_PHONE_DISPLAY, CONTACT_PHONE_E164, WHATSAPP_NUMBER } from "@/lib/config/contact";
import { contactFields } from "@/lib/forms/contact-fields";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/contact">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/contact", dict.contact.meta.title, dict.contact.meta.description);
}

export default async function ContactPage({ params }: PageProps<"/[lang]/contact">) {
  const { dict } = await resolvePage(params);
  const { contact } = dict;
  return (
    <>
      <PageHero
        eyebrow={contact.hero.eyebrow}
        title={contact.hero.title}
        body={contact.hero.body}
        visual={
          <ScreenPicture screen={SCREENS.customerSupport} alt={contact.hero.imageAlt} sizes="(min-width: 1024px) 680px, 94vw" priority className="mx-auto max-w-[680px] drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
        }
      />
      <section className="py-16 sm:py-24">
        <Container className="grid items-start gap-10 lg:grid-cols-[0.8fr_1.2fr]">
          <Reveal from="left">
            <ul className="space-y-4">
              <ContactChannel
                href={`https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(dict.common.whatsappGreeting)}`}
                external
                icon={<WhatsappGlyph className="size-6" />}
                label={contact.channels.whatsapp}
                value={CONTACT_PHONE_DISPLAY}
                hint={contact.channels.whatsappHint}
                accent="bg-[#25d366] text-white"
              />
              <ContactChannel
                href={`tel:${CONTACT_PHONE_E164}`}
                icon={<Phone aria-hidden className="size-6" />}
                label={contact.channels.phone}
                value={CONTACT_PHONE_DISPLAY}
                hint={contact.channels.phoneHint}
                accent="bg-forest-900 text-white"
              />
              <ContactChannel
                href={`mailto:${CONTACT_EMAIL}`}
                icon={<Mail aria-hidden className="size-6" />}
                label={contact.channels.email}
                value={CONTACT_EMAIL}
                hint={contact.channels.emailHint}
                accent="bg-ochre-500 text-forest-950"
              />
            </ul>
          </Reveal>
          <Reveal from="right" delay={120}>
            <FormSection title={contact.form.title}>
              <MessageForm
                fields={contactFields(contact.form)}
                messages={dict.application.validation}
                greeting={contact.form.greetingLine}
                statusMessages={{ sending: dict.common.formSending, sent: dict.common.formSent, failed: dict.common.formFailed, limited: dict.common.formRateLimited }}
                whatsappLabel={contact.form.sendWhatsapp}
                emailLabel={contact.form.sendEmail}
                note={contact.form.note}
              />
            </FormSection>
          </Reveal>
        </Container>
      </section>
    </>
  );
}
