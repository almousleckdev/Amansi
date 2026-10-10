import { Check } from "lucide-react";

type CategoryChipProps = {
  label: string;
  selected: boolean;
  onToggle: () => void;
};

export function CategoryChip({ label, selected, onToggle }: CategoryChipProps) {
  return (
    <button
      type="button"
      aria-pressed={selected}
      onClick={onToggle}
      className={`flex items-center gap-1.5 rounded-full border px-4 py-2 text-sm font-semibold transition ${
        selected ? "border-forest-900 bg-forest-900 text-white" : "border-line bg-white text-forest-950 hover:border-forest-700"
      }`}
    >
      {selected ? <Check aria-hidden className="size-3.5" strokeWidth={3} /> : null}
      {label}
    </button>
  );
}
