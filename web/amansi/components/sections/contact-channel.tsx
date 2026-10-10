import type { ReactNode } from "react";

type ContactChannelProps = {
  href: string;
  icon: ReactNode;
  label: string;
  value: string;
  hint: string;
  accent: string;
  external?: boolean;
};

export function ContactChannel({ href, icon, label, value, hint, accent, external = false }: ContactChannelProps) {
  return (
    <li>
      <a
        href={href}
        {...(external ? { target: "_blank", rel: "noopener noreferrer" } : {})}
        className="group flex items-center gap-5 rounded-3xl border border-line bg-white p-5 transition hover:-translate-y-0.5 hover:border-forest-700"
      >
        <span className={`grid size-14 shrink-0 place-items-center rounded-2xl ${accent}`}>{icon}</span>
        <span>
          <span className="block text-[13px] font-bold uppercase tracking-[0.14em] text-forest-700">{label}</span>
          <span className="block font-display text-xl font-extrabold text-forest-950">{value}</span>
          <span className="block text-sm text-muted">{hint}</span>
        </span>
      </a>
    </li>
  );
}
