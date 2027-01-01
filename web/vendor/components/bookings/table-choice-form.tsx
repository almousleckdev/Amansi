"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { describeTable, seatsOf } from "@/lib/bookings/tables";
import type { TableChoice } from "@/lib/bookings/table-choice";

type TableChoiceFormProps = {
  choices: TableChoice[];
  initialIds: string[];
  partySize: number;
  pending: boolean;
  customerIsTold: boolean;
  onConfirm: (tables: TableChoice[], message?: string) => void;
  onCancel: () => void;
};

const MAX_MESSAGE_LENGTH = 200;

export function TableChoiceForm({
  choices,
  initialIds,
  partySize,
  pending,
  customerIsTold,
  onConfirm,
  onCancel,
}: TableChoiceFormProps) {
  const [ids, setIds] = useState(() =>
    choices.filter((choice) => choice.free && initialIds.includes(choice.id)).map((choice) => choice.id),
  );
  const [message, setMessage] = useState("");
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
      {customerIsTold ? (
        <div className="flex flex-col gap-2">
          <p className="text-sm">The customer will be told about the change.</p>
          <Input
            aria-label="Message to the customer"
            placeholder="Add a few words (optional)"
            maxLength={MAX_MESSAGE_LENGTH}
            value={message}
            onChange={(event) => setMessage(event.target.value)}
          />
        </div>
      ) : null}
      <div className="flex gap-2">
        <Button type="button" size="sm" disabled={pending || seats < partySize} onClick={() => onConfirm(chosen, message.trim() || undefined)}>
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
