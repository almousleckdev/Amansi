import { Check } from "lucide-react";
import { cn } from "@/lib/utils";

export function CategoryChip({ label, selected, onToggle }: { label: string; selected: boolean; onToggle: () => void }) {
  return (
    <button
      type="button"
      aria-pressed={selected}
      onClick={onToggle}
      className={cn(
        "flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-sm transition-colors",
        selected ? "border-primary bg-primary text-primary-foreground" : "border-input bg-transparent text-foreground hover:bg-muted/50",
      )}
    >
      {selected ? <Check className="size-3.5" /> : null}
      {label}
    </button>
  );
}
