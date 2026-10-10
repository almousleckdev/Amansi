import Link from "next/link";
import type { NavItem } from "./nav-item";

type FooterLinkColumnProps = {
  title: string;
  items: NavItem[];
};

export function FooterLinkColumn({ title, items }: FooterLinkColumnProps) {
  return (
    <div>
      <h2 className="mb-4 font-sans text-[13px] font-bold uppercase tracking-[0.16em] text-ochre-400">{title}</h2>
      <ul className="space-y-3">
        {items.map((item) => (
          <li key={item.href}>
            <Link href={item.href} className="text-forest-100 transition hover:text-white">
              {item.label}
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
