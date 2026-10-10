"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { LOCALES } from "@/lib/i18n/locales";
import type { Locale } from "@/lib/i18n/locale";

type LanguageSwitcherProps = {
  lang: Locale;
  label: string;
  tone?: "light" | "dark";
};

export function LanguageSwitcher({ lang, label, tone = "light" }: LanguageSwitcherProps) {
  const pathname = usePathname();
  const rest = pathname.replace(/^\/(fr|en)(?=\/|$)/, "");
  const ring = tone === "light" ? "border-forest-900/20 bg-white" : "border-white/25 bg-white/5";
  return (
    <nav aria-label={label} className={`inline-flex rounded-full border p-0.5 text-sm font-bold ${ring}`}>
      {LOCALES.map((locale) => {
        const active = locale === lang;
        const activeClass = tone === "light" ? "bg-forest-900 text-white" : "bg-white text-forest-950";
        const idleClass = tone === "light" ? "text-forest-800 hover:bg-forest-900/10" : "text-white/80 hover:bg-white/10";
        return (
          <Link
            key={locale}
            href={`/${locale}${rest}`}
            hrefLang={locale}
            lang={locale}
            aria-current={active ? "true" : undefined}
            className={`rounded-full px-3 py-1.5 uppercase transition ${active ? activeClass : idleClass}`}
          >
            {locale}
          </Link>
        );
      })}
    </nav>
  );
}
