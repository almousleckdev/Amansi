"use client";

import { useState } from "react";
import { Plus } from "lucide-react";
import { DiningTableDialog } from "@/components/restaurant/booking-setup/dining-table-dialog";
import { SetupSection } from "@/components/restaurant/booking-setup/setup-section";
import { useSetupChange } from "@/components/restaurant/booking-setup/use-setup-change";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { describeTable, seatsOf } from "@/lib/bookings/tables";
import { bringTableBack, diningTablesKey, stopUsingTable } from "@/lib/restaurant/booking-setup";
import type { DiningTable } from "@/lib/restaurant/dining-table";

type Editing = { table: DiningTable | null };

export function DiningTableList({ locationId, tables }: { locationId: string; tables: DiningTable[] }) {
  const [editing, setEditing] = useState<Editing | null>(null);
  const change = useSetupChange({
    send: (table: DiningTable) =>
      table.active ? stopUsingTable(locationId, table.id) : bringTableBack(locationId, table.id),
    queryKey: diningTablesKey(locationId),
    saved: "Table saved.",
  });
  const inUse = tables.filter((table) => table.active);

  return (
    <SetupSection
      title="Your tables"
      description={`${inUse.length} ${inUse.length === 1 ? "table" : "tables"} in use, ${seatsOf(inUse)} seats`}
    >
      <ul className="divide-y rounded-xl border">
        {tables.map((table) => (
          <li key={table.id} className="flex flex-wrap items-center gap-2 px-3 py-2 text-sm">
            <span className="mr-auto font-medium">{describeTable(table)}</span>
            {table.active ? null : <Badge variant="secondary">Not in use</Badge>}
            <Button
              type="button"
              size="sm"
              variant="outline"
              aria-label={`Edit table ${table.number}`}
              onClick={() => setEditing({ table })}
            >
              Edit
            </Button>
            <Button
              type="button"
              size="sm"
              variant="ghost"
              aria-label={`${table.active ? "Stop using" : "Use again"} table ${table.number}`}
              disabled={change.isPending}
              onClick={() => change.mutate(table)}
            >
              {table.active ? "Stop using" : "Use again"}
            </Button>
          </li>
        ))}
      </ul>
      <Button type="button" variant="outline" className="self-start" onClick={() => setEditing({ table: null })}>
        <Plus className="size-4" />
        Add a table
      </Button>
      {editing ? (
        <DiningTableDialog
          locationId={locationId}
          table={editing.table}
          suggestedNumber={Math.max(0, ...tables.map((table) => table.number)) + 1}
          onClose={() => setEditing(null)}
        />
      ) : null}
    </SetupSection>
  );
}
