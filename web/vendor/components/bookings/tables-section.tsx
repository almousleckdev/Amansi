"use client";

import { useState } from "react";
import { TableChoiceForm } from "@/components/bookings/table-choice-form";
import { Button } from "@/components/ui/button";
import type { BookedTable } from "@/lib/bookings/booked-table";
import type { TableChoice } from "@/lib/bookings/table-choice";
import { listTables } from "@/lib/bookings/tables";

type TablesSectionProps = {
  tables: BookedTable[];
  choices: TableChoice[];
  partySize: number;
  emptyLabel: string;
  pending: boolean;
  customerIsTold?: boolean;
  onConfirm: (tables: TableChoice[], done: () => void, message?: string) => void;
};

export function TablesSection({
  tables,
  choices,
  partySize,
  emptyLabel,
  pending,
  customerIsTold = false,
  onConfirm,
}: TablesSectionProps) {
  const [editing, setEditing] = useState(false);
  if (tables.length === 0 && choices.length === 0) {
    return null;
  }

  return (
    <section aria-label="Tables" className="flex flex-col gap-3 rounded-lg border p-3 text-sm">
      <div className="flex items-center justify-between gap-3">
        <div>
          <p className="text-xs font-medium text-muted-foreground">Tables</p>
          <p className="font-medium">{tables.length > 0 ? listTables(tables) : emptyLabel}</p>
        </div>
        {choices.length > 0 && !editing ? (
          <Button type="button" size="sm" variant="outline" onClick={() => setEditing(true)}>
            Change
          </Button>
        ) : null}
      </div>
      {editing ? (
        <TableChoiceForm
          choices={choices}
          initialIds={tables.map((table) => table.id)}
          partySize={partySize}
          pending={pending}
          customerIsTold={customerIsTold}
          onConfirm={(picked, message) => onConfirm(picked, () => setEditing(false), message)}
          onCancel={() => setEditing(false)}
        />
      ) : null}
    </section>
  );
}
