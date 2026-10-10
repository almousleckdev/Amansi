"use client";

import { Menu, X } from "lucide-react";
import { useEffect, useState } from "react";
import { ButtonLink } from "@/components/ui/button-link";
import { LanguageSwitcher } from "./language-switcher";
import { NavLink } from "./nav-link";
import type { NavItem } from "./nav-item";
import type { Locale } from "@/lib/i18n/locale";

type MobileMenuProps = {
  lang: Locale;
  items: NavItem[];
  applyHref: string;
  applyLabel: string;
  openLabel: string;
  closeLabel: string;
  languageLabel: string;
};

export function MobileMenu({ lang, items, applyHref, applyLabel, openLabel, closeLabel, languageLabel }: MobileMenuProps) {
  const [open, setOpen] = useState(false);

  useEffect(() => {
    document.body.style.overflow = open ? "hidden" : "";
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOpen(false);
    };
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <div className="lg:hidden">
      <button
        type="button"
        aria-expanded={open}
        aria-controls="mobile-menu"
        aria-label={open ? closeLabel : openLabel}
        onClick={() => setOpen((value) => !value)}
        className="grid size-11 place-items-center rounded-full border border-forest-900/20 text-forest-900"
      >
        {open ? <X aria-hidden className="size-5" /> : <Menu aria-hidden className="size-5" />}
      </button>
      {open ? (
        <div id="mobile-menu" className="fixed inset-x-0 bottom-0 top-[73px] z-40 overflow-y-auto bg-paper px-5 pb-10 pt-6">
          <ul className="divide-y divide-line">
            {items.map((item) => (
              <li key={item.href}>
                <NavLink item={item} onNavigate={() => setOpen(false)} className="block py-4 font-display text-3xl font-extrabold" />
              </li>
            ))}
          </ul>
          <div className="mt-8 flex flex-wrap items-center gap-4">
            <ButtonLink href={applyHref} variant="ochre">
              {applyLabel}
            </ButtonLink>
            <LanguageSwitcher lang={lang} label={languageLabel} />
          </div>
        </div>
      ) : null}
    </div>
  );
}
