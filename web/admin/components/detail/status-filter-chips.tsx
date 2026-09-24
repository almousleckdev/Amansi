import { cn } from "@/lib/utils";

export type StatusFilterOption<T extends string> = { value: T | "ALL"; label: string };

export function StatusFilterChips<T extends string>({
  options,
  selected,
  counts,
  onSelect,
}: {
  options: StatusFilterOption<T>[];
  selected: T | "ALL";
  counts: Record<string, number>;
  onSelect: (value: T | "ALL") => void;
}) {
  return (
    <div className="flex flex-wrap gap-1.5">
      {options.map((option) => (
        <button
          key={option.value}
          type="button"
          onClick={() => onSelect(option.value)}
          className={cn(
            "rounded-full border px-3 py-1 text-sm transition-colors",
            selected === option.value
              ? "border-primary bg-primary text-primary-foreground"
              : "text-muted-foreground hover:bg-muted",
          )}
        >
          {option.label} <span className="opacity-70">{counts[option.value] ?? 0}</span>
        </button>
      ))}
    </div>
  );
}
