import { Mail, MessageCircle, Phone } from "lucide-react";
import { BogolanBand } from "@/components/ui/bogolan-band";
import { Container } from "@/components/ui/container";
import { CONTACT_EMAIL, CONTACT_PHONE_DISPLAY, CONTACT_PHONE_E164, WHATSAPP_NUMBER } from "@/lib/config/contact";
import type { LocalizedPage } from "@/lib/i18n/localized-page";
import { localizedPath } from "@/lib/i18n/localized-path";
import { BrandMark } from "./brand-mark";
import { buildNavItems } from "./build-nav-items";
import { CopyrightYear } from "./copyright-year";
import { FooterLinkColumn } from "./footer-link-column";
import { LanguageSwitcher } from "./language-switcher";

export function SiteFooter({ lang, dict }: LocalizedPage) {
  const { footer } = dict;
  const company = buildNavItems(lang, dict.nav);
  const join = [
    { href: localizedPath(lang, "/apply/vendor"), label: footer.restaurantApply },
    { href: localizedPath(lang, "/apply/rider"), label: footer.riderApply },
    { href: localizedPath(lang, "/partner-up"), label: footer.partnerUp },
  ];
  const legal = [
    { href: localizedPath(lang, "/legal/privacy"), label: footer.privacy },
    { href: localizedPath(lang, "/legal/terms"), label: footer.terms },
    { href: localizedPath(lang, "/legal/refunds"), label: footer.refunds },
    { href: localizedPath(lang, "/legal/cookies"), label: footer.cookies },
  ];
  const contactLink = "inline-flex items-center gap-3 text-forest-100 transition hover:text-white";
  return (
    <footer className="bg-forest-950 text-white">
      <BogolanBand className="text-ochre-500/30" height={40} />
      <Container className="grid gap-12 pb-10 pt-14 md:grid-cols-2 lg:grid-cols-[1.4fr_1fr_1fr_1fr]">
        <div className="space-y-6">
          <BrandMark href={localizedPath(lang)} label={dict.nav.home} tone="dark" />
          <p className="max-w-xs text-forest-100">{footer.blurb}</p>
          <ul className="space-y-3">
            <li>
              <a href={`tel:${CONTACT_PHONE_E164}`} className={contactLink}>
                <Phone aria-hidden className="size-4 text-ochre-400" />
                {CONTACT_PHONE_DISPLAY}
              </a>
            </li>
            <li>
              <a href={`https://wa.me/${WHATSAPP_NUMBER}`} className={contactLink} target="_blank" rel="noopener noreferrer">
                <MessageCircle aria-hidden className="size-4 text-ochre-400" />
                {dict.common.chatWhatsapp}
              </a>
            </li>
            <li>
              <a href={`mailto:${CONTACT_EMAIL}`} className={contactLink}>
                <Mail aria-hidden className="size-4 text-ochre-400" />
                {CONTACT_EMAIL}
              </a>
            </li>
          </ul>
        </div>
        <FooterLinkColumn title={footer.company} items={company} />
        <FooterLinkColumn title={footer.join} items={join} />
        <FooterLinkColumn title={footer.legal} items={legal} />
      </Container>
      <Container className="flex flex-col items-start justify-between gap-4 border-t border-white/10 py-6 text-sm text-forest-200 sm:flex-row sm:items-center">
        <p>
          © <CopyrightYear /> Naddina. {footer.rights}
        </p>
        <LanguageSwitcher lang={lang} label={dict.common.language} tone="dark" />
      </Container>
    </footer>
  );
}
