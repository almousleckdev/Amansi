import type { Metadata } from "next";
import { FormSection } from "@/components/forms/form-section";
import { MessageForm } from "@/components/forms/message-form";
import { FeatureSection } from "@/components/sections/feature-section";
import { ProcessSection } from "@/components/sections/process-section";
import { ButtonLink } from "@/components/ui/button-link";
import { Container } from "@/components/ui/container";
import { CtaBand } from "@/components/ui/cta-band";
import { PageHero } from "@/components/ui/page-hero";
import { partnerUpFields } from "@/lib/forms/partner-up-fields";
import { localizedPath } from "@/lib/i18n/localized-path";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { pageMetadata } from "@/lib/seo/page-metadata";

export async function generateMetadata({ params }: PageProps<"/[lang]/partner-up">): Promise<Metadata> {
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, "/partner-up", dict.partnerUp.meta.title, dict.partnerUp.meta.description);
}

export default async function PartnerUpPage({ params }: PageProps<"/[lang]/partner-up">) {
  const { lang, dict } = await resolvePage(params);
  const { partnerUp } = dict;
  return (
    <>
      <PageHero eyebrow={partnerUp.hero.eyebrow} title={partnerUp.hero.title} body={partnerUp.hero.body} />
      <FeatureSection title={partnerUp.ways.title} items={partnerUp.ways.items} columns={2} />
      <ProcessSection title={partnerUp.process.title} items={partnerUp.process.items} />
      <FeatureSection title={partnerUp.principles.title} items={partnerUp.principles.items} columns={3} />
      <section id="form" className="scroll-mt-24 py-16 sm:py-24">
        <Container>
          <FormSection title={partnerUp.form.title}>
            <MessageForm
              fields={partnerUpFields(partnerUp.form)}
              messages={dict.application.validation}
              greeting={partnerUp.form.greetingLine}
              statusMessages={{ sending: dict.common.formSending, sent: dict.common.formSent, failed: dict.common.formFailed, limited: dict.common.formRateLimited }}
              whatsappLabel={partnerUp.form.sendWhatsapp}
              emailLabel={partnerUp.form.sendEmail}
              note={partnerUp.form.note}
            />
          </FormSection>
        </Container>
      </section>
      <CtaBand title={partnerUp.cta.title} body={partnerUp.cta.body}>
        <ButtonLink href={localizedPath(lang, "/contact")} variant="ochre">
          {partnerUp.cta.contact}
        </ButtonLink>
      </CtaBand>
    </>
  );
}
