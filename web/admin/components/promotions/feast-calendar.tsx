"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ErrorState } from "@/components/feedback/error-state";
import { FeastFormDialog } from "@/components/promotions/feast-form-dialog";
import type { Feast } from "@/lib/promotions/feast";
import { describeFeastDates } from "@/lib/promotions/presentation";
import { FEASTS_KEY, fetchFeasts } from "@/lib/promotions/queries";

export function FeastCalendar({ canManage }: { canManage: boolean }) {
  const [editing, setEditing] = useState<Feast | "new" | null>(null);
  const { data, isError, refetch } = useQuery({ queryKey: FEASTS_KEY, queryFn: fetchFeasts });

  return (
    <section aria-labelledby="feast-calendar" className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
      <header className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h2 id="feast-calendar" className="text-sm font-semibold">
            Event calendar
          </h2>
          <p className="text-xs text-muted-foreground">Restaurants see these events, with their dates, when they make a promotion.</p>
        </div>
        {canManage ? (
          <Button size="sm" variant="outline" onClick={() => setEditing("new")}>
            <Plus className="size-4" />
            Add an event
          </Button>
        ) : null}
      </header>
      {isError ? <ErrorState onRetry={() => void refetch()} /> : null}
      <ul className="divide-y">
        {(data ?? []).map((feast) => {
          const dates = describeFeastDates(feast);
          return (
            <li key={feast.id} className="flex flex-wrap items-center gap-3 py-2">
              <span className="min-w-32 text-sm font-medium">{feast.name}</span>
              {dates ? <span className="text-sm text-muted-foreground">{dates}</span> : <Badge variant="secondary">Date to confirm</Badge>}
              {canManage ? (
                <Button size="sm" variant="ghost" className="ml-auto" aria-label={`Edit ${feast.name}`} onClick={() => setEditing(feast)}>
                  Edit
                </Button>
              ) : null}
            </li>
          );
        })}
      </ul>
      {editing ? <FeastFormDialog feast={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} /> : null}
    </section>
  );
}
