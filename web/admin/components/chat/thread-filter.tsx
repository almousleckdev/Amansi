"use client";

import { Button } from "@/components/ui/button";

type ThreadFilterProps = { unreadOnly: boolean; onChange: (unreadOnly: boolean) => void };

export function ThreadFilter({ unreadOnly, onChange }: ThreadFilterProps) {
  return (
    <div role="group" aria-label="Filter conversations" className="flex gap-1 border-b p-2">
      <Button type="button" size="sm" variant={unreadOnly ? "ghost" : "secondary"} aria-pressed={!unreadOnly} onClick={() => onChange(false)}>
        All
      </Button>
      <Button type="button" size="sm" variant={unreadOnly ? "secondary" : "ghost"} aria-pressed={unreadOnly} onClick={() => onChange(true)}>
        Unread
      </Button>
    </div>
  );
}
