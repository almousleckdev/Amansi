import { CheckCircle2, Store } from "lucide-react";
import Link from "next/link";
import type { ReactNode } from "react";

type VendorOutcomePanelProps = {
  tone: "success" | "info";
  title: string;
  body: string;
  panelLabel: string;
  panelUrl: string | null;
  homeLabel?: string;
  homeHref?: string;
  extra?: ReactNode;
};

export function VendorOutcomePanel({ tone, title, body, panelLabel, panelUrl, homeLabel, homeHref, extra }: VendorOutcomePanelProps) {
  const Icon = tone === "success" ? CheckCircle2 : Store;
  return (
    <div className="space-y-6 py-4 text-center sm:text-left">
      <span className="mx-auto grid size-16 place-items-center rounded-full bg-forest-900 text-ochre-400 sm:mx-0">
        <Icon aria-hidden className="size-8" />
      </span>
      <h2 className="text-3xl font-extrabold text-forest-950">{title}</h2>
      <p className="max-w-xl text-lg leading-relaxed text-muted">{body}</p>
      {extra}
      <div className="flex flex-wrap justify-center gap-3 sm:justify-start">
        {panelUrl ? (
          <a href={panelUrl} target="_blank" rel="noopener noreferrer" className="inline-flex items-center rounded-full bg-forest-900 px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-forest-700">
            {panelLabel}
          </a>
        ) : null}
        {homeLabel && homeHref ? (
          <Link href={homeHref} className="inline-flex items-center rounded-full border border-forest-900/25 px-5 py-2.5 text-sm font-semibold text-forest-900 transition hover:border-forest-900">
            {homeLabel}
          </Link>
        ) : null}
      </div>
    </div>
  );
}
