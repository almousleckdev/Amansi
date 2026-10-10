import { CheckCircle2, Clock, ShieldAlert } from "lucide-react";
import Link from "next/link";
import type { RiderAccountState } from "@/lib/apply/rider/rider-account-state";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";

type RiderStatusPanelProps = {
  lang: Locale;
  copy: ApplicationCopy["rider"]["status"];
  account: RiderAccountState;
};

const RESTRICTIONS = {
  REJECTED: "rejected",
  SUSPENDED: "suspended",
  DEACTIVATED: "deactivated",
} as const;

export function RiderStatusPanel({ lang, copy, account }: RiderStatusPanelProps) {
  const restriction = account.status ? RESTRICTIONS[account.status as keyof typeof RESTRICTIONS] : undefined;
  const Icon = restriction ? ShieldAlert : account.status === "APPROVED" ? CheckCircle2 : Clock;
  const title = restriction ? copy[restriction].title : copy.pending.title;

  return (
    <div className="space-y-6 py-4 text-center sm:text-left">
      <span className={`mx-auto grid size-16 place-items-center rounded-full sm:mx-0 ${restriction ? "bg-clay-500 text-white" : "bg-forest-900 text-ochre-400"}`}>
        <Icon aria-hidden className="size-8" />
      </span>
      <h2 className="text-3xl font-extrabold text-forest-950">{title}</h2>
      {restriction ? (
        <div className="max-w-xl space-y-3 text-lg leading-relaxed text-muted">
          <p>{copy[restriction].intro}</p>
          <p className="rounded-2xl bg-clay-500/10 px-5 py-4 font-semibold text-forest-950">{account.statusReason ?? copy.noReason}</p>
          {restriction === "rejected" ? <p>{copy.correction}</p> : null}
        </div>
      ) : (
        <p className="max-w-xl text-lg leading-relaxed text-muted">{copy.pending.body}</p>
      )}
      <div className="flex flex-wrap justify-center gap-3 sm:justify-start">
        <Link href={localizedPath(lang)} className="inline-flex rounded-full bg-forest-900 px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-forest-700">
          {copy.home}
        </Link>
        {restriction ? (
          <Link href={localizedPath(lang, "/contact")} className="inline-flex rounded-full border border-forest-900/25 px-5 py-2.5 text-sm font-semibold text-forest-900 transition hover:border-forest-900">
            {copy.support}
          </Link>
        ) : null}
      </div>
    </div>
  );
}
