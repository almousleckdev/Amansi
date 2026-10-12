import { ButtonLink } from "@/components/ui/button-link";
import { Container } from "@/components/ui/container";
import type { LocalizedPage } from "@/lib/i18n/localized-page";
import { localizedPath } from "@/lib/i18n/localized-path";
import { BrandMark } from "./brand-mark";
import { buildNavItems } from "./build-nav-items";
import { LanguageSwitcher } from "./language-switcher";
import { MobileMenu } from "./mobile-menu";
import { NavLink } from "./nav-link";

export function SiteHeader({ lang, dict }: LocalizedPage) {
  const items = buildNavItems(lang, dict.nav);
  const applyHref = localizedPath(lang, "/apply");
  return (
    <header className="sticky top-0 z-50 border-b border-line bg-paper lg:bg-paper/90 lg:backdrop-blur-md">
      <Container className="flex h-[72px] items-center justify-between gap-6">
        <BrandMark href={localizedPath(lang)} label={dict.nav.home} />
        <nav aria-label={dict.nav.primary} className="hidden items-center gap-8 lg:flex">
          {items.map((item) => (
            <NavLink key={item.href} item={item} className="text-[15px] font-semibold transition" />
          ))}
        </nav>
        <div className="hidden items-center gap-4 lg:flex">
          <LanguageSwitcher lang={lang} label={dict.common.language} />
          <ButtonLink href={applyHref} variant="forest" className="!py-2.5">
            {dict.nav.apply}
          </ButtonLink>
        </div>
        <MobileMenu
          lang={lang}
          items={items}
          applyHref={applyHref}
          applyLabel={dict.nav.apply}
          openLabel={dict.common.openMenu}
          closeLabel={dict.common.closeMenu}
          languageLabel={dict.common.language}
        />
      </Container>
    </header>
  );
}
