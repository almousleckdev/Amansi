"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import type { NavItem } from "./nav-item";

type NavLinkProps = {
  item: NavItem;
  className?: string;
  onNavigate?: () => void;
};

export function NavLink({ item, className = "", onNavigate }: NavLinkProps) {
  const pathname = usePathname();
  const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
  return (
    <Link
      href={item.href}
      onClick={onNavigate}
      aria-current={active ? "page" : undefined}
      className={`${className} ${active ? "text-forest-950" : "text-forest-800/75 hover:text-forest-950"}`}
    >
      {item.label}
    </Link>
  );
}
