import { APP_STORE_URL, GOOGLE_PLAY_URL } from "@/lib/config/site";
import type { Dictionary } from "@/lib/i18n/dictionary";
import { StoreBadge } from "./store-badge";

type StoreBadgesProps = {
  common: Dictionary["common"];
  appStoreUrl?: string | null;
  googlePlayUrl?: string | null;
  tone?: "light" | "dark";
};

export function StoreBadges({
  common,
  appStoreUrl = APP_STORE_URL,
  googlePlayUrl = GOOGLE_PLAY_URL,
  tone = "dark",
}: StoreBadgesProps) {
  return (
    <div className="flex flex-wrap gap-3">
      <StoreBadge store="apple" caption={common.downloadOn} name={common.appStore} href={appStoreUrl} comingSoon={common.comingSoon} tone={tone} />
      <StoreBadge store="google" caption={common.getItOn} name={common.googlePlay} href={googlePlayUrl} comingSoon={common.comingSoon} tone={tone} />
    </div>
  );
}
