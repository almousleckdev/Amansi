import { Star } from "lucide-react";
import { cn } from "@/lib/utils";

type RatingPickerProps = {
  value: number | null;
  onChange: (value: number) => void;
};

export function RatingPicker({ value, onChange }: RatingPickerProps) {
  return (
    <div role="radiogroup" aria-label="Rating" className="flex gap-1">
      {[1, 2, 3, 4, 5].map((position) => (
        <button
          key={position}
          type="button"
          role="radio"
          aria-checked={value === position}
          aria-label={position === 1 ? "1 star" : `${position} stars`}
          onClick={() => onChange(position)}
          className="rounded-md p-1 focus-visible:outline-2 focus-visible:outline-ring"
        >
          <Star className={cn("size-7", value !== null && position <= value ? "fill-attention text-attention" : "text-muted-foreground/40")} />
        </button>
      ))}
    </div>
  );
}
