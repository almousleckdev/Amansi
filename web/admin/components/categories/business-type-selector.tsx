import { Label } from "@/components/ui/label";
import type { BusinessType } from "@/lib/categories/business-type";
import { BUSINESS_TYPE_OPTIONS } from "@/lib/categories/business-type-options";
import { cn } from "@/lib/utils";

export function BusinessTypeSelector({ selected, onChange }: { selected: BusinessType[]; onChange: (value: BusinessType[]) => void }) {
  function toggle(value: BusinessType) {
    onChange(selected.includes(value) ? selected.filter((item) => item !== value) : [...selected, value]);
  }

  return (
    <div className="flex flex-col gap-1.5">
      <Label>Recommended for business types</Label>
      <p className="text-xs text-muted-foreground">
        Vendors who pick one of these business types see this category first and have it preselected as their primary category.
      </p>
      <div className="flex flex-wrap gap-2">
        {BUSINESS_TYPE_OPTIONS.map((option) => (
          <button
            key={option.value}
            type="button"
            aria-pressed={selected.includes(option.value)}
            onClick={() => toggle(option.value)}
            className={cn(
              "rounded-full border px-3 py-1 text-sm transition-colors",
              selected.includes(option.value)
                ? "border-primary bg-primary text-primary-foreground"
                : "border-input bg-transparent hover:bg-muted/50",
            )}
          >
            {option.label}
          </button>
        ))}
      </div>
    </div>
  );
}
