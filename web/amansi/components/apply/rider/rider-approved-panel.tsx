import { BadgeCheck } from "lucide-react";
import Link from "next/link";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";

type RiderApprovedPanelProps = {
  lang: Locale;
  copy: ApplicationCopy["rider"]["status"];
};

export function RiderApprovedPanel({ lang, copy }: RiderApprovedPanelProps) {
  return (
    <div className="space-y-6 py-4 text-center sm:text-left">
      <span className="mx-auto grid size-16 place-items-center rounded-full bg-forest-900 text-ochre-400 sm:mx-0">
        <BadgeCheck aria-hidden className="size-8" />
      </span>
      <h2 className="text-3xl font-extrabold text-forest-950">{copy.approved.title}</h2>
      <p className="max-w-xl text-lg leading-relaxed text-muted">{copy.approved.body}</p>
      <Link href={localizedPath(lang)} className="inline-flex rounded-full bg-forest-900 px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-forest-700">
        {copy.home}
      </Link>
    </div>
  );
}
