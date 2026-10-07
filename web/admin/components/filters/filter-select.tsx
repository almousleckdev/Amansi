"use client";

import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";

export const ALL_OPTIONS = "ALL";

export type FilterOption<T extends string> = { value: T; label: string; count?: number };

type FilterSelectProps<T extends string> = {
  label: string;
  allLabel: string;
  allCount?: number;
  value: T | typeof ALL_OPTIONS;
  options: FilterOption<T>[];
  onChange: (value: T | typeof ALL_OPTIONS) => void;
};

function OptionLabel({ label, count }: { label: string; count?: number }) {
  return (
    <span className="flex w-full items-center justify-between gap-4">
      <span>{label}</span>
      {count !== undefined ? <span className="text-xs text-muted-foreground tabular-nums">{count}</span> : null}
    </span>
  );
}

export function FilterSelect<T extends string>({ label, allLabel, allCount, value, options, onChange }: FilterSelectProps<T>) {
  return (
    <label className="flex flex-col gap-1 text-xs font-medium text-muted-foreground">
      {label}
      <Select value={value} onValueChange={(next) => onChange(next as T | typeof ALL_OPTIONS)}>
        <SelectTrigger aria-label={label} className="w-48 bg-card text-sm font-normal text-foreground">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value={ALL_OPTIONS}>
            <OptionLabel label={allLabel} count={allCount} />
          </SelectItem>
          {options.map((option) => (
            <SelectItem key={option.value} value={option.value}>
              <OptionLabel label={option.label} count={option.count} />
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </label>
  );
}
