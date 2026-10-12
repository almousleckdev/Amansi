import type { Metadata } from "next";
import { LOCALES } from "@/lib/i18n/locales";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";

export function pageMetadata(lang: Locale, path: string, title: string, description: string): Metadata {
  const languages = Object.fromEntries(LOCALES.map((locale) => [locale, localizedPath(locale, path)]));
  return {
    title,
    description,
    alternates: { canonical: localizedPath(lang, path), languages },
    openGraph: {
      title,
      description,
      locale: lang === "fr" ? "fr_ML" : "en_US",
      type: "website",
      siteName: "Naddina",
    },
  };
}
