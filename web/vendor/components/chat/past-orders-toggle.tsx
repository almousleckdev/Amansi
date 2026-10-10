"use client";

import { ChevronDown, ChevronUp } from "lucide-react";

type PastOrdersToggleProps = { count: number; expanded: boolean; onToggle: () => void };

export function PastOrdersToggle({ count, expanded, onToggle }: PastOrdersToggleProps) {
  const Icon = expanded ? ChevronUp : ChevronDown;
  return (
    <button
      type="button"
      aria-expanded={expanded}
      className="flex w-full items-center justify-between px-3 py-2.5 text-left text-xs font-medium text-muted-foreground hover:bg-muted/60"
      onClick={onToggle}
    >
      <span>Past orders ({count})</span>
      <Icon className="size-4" />
    </button>
  );
}
