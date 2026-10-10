import type { Dictionary } from "@/lib/i18n/dictionary";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";
import type { NavItem } from "./nav-item";

export function buildNavItems(lang: Locale, nav: Dictionary["nav"]): NavItem[] {
  return [
    { href: localizedPath(lang, "/customers"), label: nav.customers },
    { href: localizedPath(lang, "/business"), label: nav.business },
    { href: localizedPath(lang, "/partners"), label: nav.partners },
    { href: localizedPath(lang, "/about"), label: nav.about },
    { href: localizedPath(lang, "/help"), label: nav.help },
    { href: localizedPath(lang, "/contact"), label: nav.contact },
  ];
}
