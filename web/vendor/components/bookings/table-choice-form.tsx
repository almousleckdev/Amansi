"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { describeTable, seatsOf } from "@/lib/bookings/tables";
import type { TableChoice } from "@/lib/bookings/table-choice";

type TableChoiceFormProps = {
  choices: TableChoice[];
  initialIds: string[];
  partySize: number;
  pending: boolean;
  onConfirm: (tables: TableChoice[]) => void;
  onCancel: () => void;
};

export function TableChoiceForm({ choices, initialIds, partySize, pending, onConfirm, onCancel }: TableChoiceFormProps) {
  const [ids, setIds] = useState(() =>
    choices.filter((choice) => choice.free && initialIds.includes(choice.id)).map((choice) => choice.id),
  );
  const chosen = choices.filter((choice) => ids.includes(choice.id));
  const seats = seatsOf(chosen);

  return (
    <div className="flex flex-col gap-3">
      <p className="text-sm text-muted-foreground">
        {seats} seats chosen for {partySize} guests
      </p>
      <div className="flex max-h-64 flex-col gap-1 overflow-y-auto">
        {choices.map((choice) => (
          <label key={choice.id} className="flex items-center gap-2 rounded-lg px-1 py-1.5 text-sm has-disabled:opacity-60">
            <input
              type="checkbox"
              className="size-4 accent-primary"
              checked={ids.includes(choice.id)}
              disabled={!choice.free}
              onChange={(event) =>
                setIds(event.target.checked ? [...ids, choice.id] : ids.filter((id) => id !== choice.id))
              }
            />
            {describeTable(choice)}
            {choice.free ? null : <span className="ml-auto text-xs text-muted-foreground">Taken</span>}
          </label>
        ))}
      </div>
      <div className="flex gap-2">
        <Button type="button" size="sm" disabled={pending || seats < partySize} onClick={() => onConfirm(chosen)}>
          {pending ? <Loader2 className="animate-spin" /> : null}
          Use these tables
        </Button>
        <Button type="button" size="sm" variant="outline" disabled={pending} onClick={onCancel}>
          Cancel
        </Button>
      </div>
    </div>
  );
}
