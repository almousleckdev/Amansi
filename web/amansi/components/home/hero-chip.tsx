import type { LucideIcon } from "lucide-react";

type HeroChipProps = {
  icon: LucideIcon;
  text: string;
  detail?: string;
  className?: string;
};

export function HeroChip({ icon: Icon, text, detail, className = "" }: HeroChipProps) {
  return (
    <div className={`absolute z-10 flex items-center gap-3 rounded-2xl bg-white px-4 py-3 text-forest-950 shadow-[0_18px_40px_-12px_rgba(0,0,0,0.5)] ${className}`}>
      <span className="grid size-9 shrink-0 place-items-center rounded-full bg-ochre-500 text-forest-950">
        <Icon aria-hidden className="size-[18px]" />
      </span>
      <span className="text-sm font-bold leading-tight">
        {text}
        {detail ? <span className="mt-0.5 block font-display text-lg tracking-[0.3em] text-forest-700">{detail}</span> : null}
      </span>
    </div>
  );
}
