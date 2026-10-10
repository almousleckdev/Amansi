import { Apple, Play } from "lucide-react";

type StoreBadgeProps = {
  store: "apple" | "google";
  caption: string;
  name: string;
  href: string | null;
  comingSoon: string;
  tone?: "light" | "dark";
};

export function StoreBadge({ store, caption, name, href, comingSoon, tone = "dark" }: StoreBadgeProps) {
  const Icon = store === "apple" ? Apple : Play;
  const palette =
    tone === "dark"
      ? "border-white/25 bg-white/10 text-white"
      : "border-forest-900/20 bg-forest-950 text-white";
  const content = (
    <>
      <Icon aria-hidden className="size-7 shrink-0" fill="currentColor" strokeWidth={1.5} />
      <span className="flex flex-col text-left leading-tight">
        <span className="text-[11px] uppercase tracking-wide opacity-75">{href ? caption : comingSoon}</span>
        <span className="text-lg font-bold">{name}</span>
      </span>
    </>
  );
  const classes = `inline-flex min-w-[170px] items-center gap-3 rounded-2xl border px-4 py-2.5 ${palette}`;
  if (!href) {
    return (
      <span className={`${classes} cursor-not-allowed opacity-80`} aria-disabled="true">
        {content}
      </span>
    );
  }
  return (
    <a href={href} className={`${classes} transition hover:bg-white/20`} target="_blank" rel="noopener noreferrer">
      {content}
    </a>
  );
}
