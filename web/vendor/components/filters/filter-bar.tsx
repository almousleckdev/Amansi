"use client";

import type { ReactNode } from "react";
import { FilterX } from "lucide-react";
import { Button } from "@/components/ui/button";

type FilterBarProps = {
  leading?: ReactNode;
  search?: ReactNode;
  children?: ReactNode;
  activeCount: number;
  onClear: () => void;
  summary?: string;
};

export function FilterBar({ leading, search, children, activeCount, onClear, summary }: FilterBarProps) {
  return (
    <section aria-label="Filters" className="flex flex-col gap-3 rounded-2xl border bg-card/60 p-3 sm:p-4">
      <div className="flex flex-col gap-3 lg:flex-row lg:flex-wrap lg:items-end">
        {leading}
        {search}
        {children}
        {activeCount > 0 ? (
          <Button type="button" variant="ghost" size="sm" onClick={onClear} className="lg:ml-auto">
            <FilterX className="size-4" />
            Clear {activeCount === 1 ? "filter" : `${activeCount} filters`}
          </Button>
        ) : null}
      </div>
      {summary ? (
        <p className="text-xs text-muted-foreground" aria-live="polite">
          {summary}
        </p>
      ) : null}
    </section>
  );
}
