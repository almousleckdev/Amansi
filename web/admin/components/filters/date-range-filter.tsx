"use client";

import { Input } from "@/components/ui/input";
import { isDateRangeValid, type DateRange } from "@/lib/filters/date-range";

type DateRangeFilterProps = {
  label: string;
  value: DateRange;
  onChange: (value: DateRange) => void;
};

export function DateRangeFilter({ label, value, onChange }: DateRangeFilterProps) {
  const valid = isDateRangeValid(value);

  return (
    <fieldset className="flex flex-col gap-1">
      <legend className="mb-1 text-xs font-medium text-muted-foreground">{label}</legend>
      <div className="flex items-center gap-2">
        <Input
          type="date"
          aria-label={`${label} from`}
          aria-invalid={!valid}
          value={value.from}
          max={value.to || undefined}
          onChange={(event) => onChange({ ...value, from: event.target.value })}
          className="w-36 bg-card text-sm"
        />
        <span className="text-xs text-muted-foreground" aria-hidden>
          to
        </span>
        <Input
          type="date"
          aria-label={`${label} to`}
          aria-invalid={!valid}
          value={value.to}
          min={value.from || undefined}
          onChange={(event) => onChange({ ...value, to: event.target.value })}
          className="w-36 bg-card text-sm"
        />
      </div>
      {!valid ? <p className="text-xs text-destructive">The end date is before the start date.</p> : null}
    </fieldset>
  );
}
