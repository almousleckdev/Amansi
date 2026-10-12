import type { Metadata } from "next";
import { Bricolage_Grotesque, Figtree } from "next/font/google";
import { OrganizationJsonLd } from "@/components/layout/organization-json-ld";
import { SiteFooter } from "@/components/layout/site-footer";
import { SiteHeader } from "@/components/layout/site-header";
import { WhatsappFloat } from "@/components/layout/whatsapp-float";
import { SITE_URL } from "@/lib/config/site";
import { LOCALES } from "@/lib/i18n/locales";
import { resolvePage } from "@/lib/i18n/resolve-page";
import "../globals.css";

const display = Bricolage_Grotesque({
  variable: "--font-bricolage",
  subsets: ["latin"],
  weight: ["600", "700", "800"],
});

const sans = Figtree({
  variable: "--font-figtree",
  subsets: ["latin"],
});

export function generateStaticParams() {
  return LOCALES.map((lang) => ({ lang }));
}

export async function generateMetadata({ params }: LayoutProps<"/[lang]">): Promise<Metadata> {
  const { dict } = await resolvePage(params);
  return {
    metadataBase: new URL(SITE_URL),
    title: { default: `Naddina · ${dict.meta.tagline}`, template: "%s · Naddina" },
    description: dict.meta.description,
  };
}

export default async function LocaleLayout({ children, params }: LayoutProps<"/[lang]">) {
  const page = await resolvePage(params);
  return (
    <html lang={page.lang} className={`${display.variable} ${sans.variable}`}>
      <body className="flex min-h-screen flex-col">
        <noscript>
          <style>{"[data-reveal]{opacity:1!important;transform:none!important}"}</style>
        </noscript>
        <a
          href="#content"
          className="sr-only z-[60] rounded-full bg-ochre-500 px-4 py-2 font-semibold text-forest-950 focus:not-sr-only focus:fixed focus:left-4 focus:top-4"
        >
          {page.dict.common.skipToContent}
        </a>
        <OrganizationJsonLd description={page.dict.meta.description} />
        <SiteHeader {...page} />
        <main id="content" className="flex-1">
          {children}
        </main>
        <SiteFooter {...page} />
        <WhatsappFloat label={page.dict.common.whatsappLabel} greeting={page.dict.common.whatsappGreeting} />
      </body>
    </html>
  );
}
