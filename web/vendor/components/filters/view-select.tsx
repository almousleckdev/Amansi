"use client";

import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";

export type ViewOption<T extends string> = { value: T; label: string; count?: number };

type ViewSelectProps<T extends string> = {
  label: string;
  value: T;
  options: ViewOption<T>[];
  onChange: (value: T) => void;
};

export function ViewSelect<T extends string>({ label, value, options, onChange }: ViewSelectProps<T>) {
  return (
    <label className="flex flex-col gap-1 text-xs font-medium text-muted-foreground">
      {label}
      <Select value={value} onValueChange={(next) => onChange(next as T)}>
        <SelectTrigger aria-label={label} className="w-48 bg-card text-sm font-normal text-foreground">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {options.map((option) => (
            <SelectItem key={option.value} value={option.value}>
              <span className="flex w-full items-center justify-between gap-4">
                <span>{option.label}</span>
                {option.count !== undefined ? <span className="text-xs text-muted-foreground tabular-nums">{option.count}</span> : null}
              </span>
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </label>
  );
}
