"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { useSetupChange } from "@/components/restaurant/booking-setup/use-setup-change";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { diningTablesKey, saveTable } from "@/lib/restaurant/booking-setup";
import { HIGHEST_TABLE_NUMBER, LONGEST_AREA, MOST_SEATS, parseWhole } from "@/lib/restaurant/booking-setup-limits";
import type { DiningTable } from "@/lib/restaurant/dining-table";
import type { DiningTableDetails } from "@/lib/restaurant/dining-table-details";

type DiningTableDialogProps = {
  locationId: string;
  table: DiningTable | null;
  suggestedNumber: number;
  onClose: () => void;
};

export function DiningTableDialog({ locationId, table, suggestedNumber, onClose }: DiningTableDialogProps) {
  const [number, setNumber] = useState(String(table?.number ?? suggestedNumber));
  const [seats, setSeats] = useState(String(table?.seats ?? 4));
  const [area, setArea] = useState(table?.area ?? "");
  const save = useSetupChange({
    send: (details: DiningTableDetails) => saveTable(locationId, table?.id ?? null, details),
    queryKey: diningTablesKey(locationId),
    saved: "Table saved.",
    onSaved: onClose,
  });

  const validNumber = parseWhole(number, 1, HIGHEST_TABLE_NUMBER);
  const validSeats = parseWhole(seats, 1, MOST_SEATS);

  function handleSave() {
    if (validNumber === null || validSeats === null) return;
    save.mutate({ number: validNumber, seats: validSeats, area: area.trim() === "" ? null : area.trim() });
  }

  return (
    <Dialog open onOpenChange={(next) => !next && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{table ? `Table ${table.number}` : "New table"}</DialogTitle>
          <DialogDescription>
            A number from 1 to {HIGHEST_TABLE_NUMBER}, and 1 to {MOST_SEATS} seats.
          </DialogDescription>
        </DialogHeader>
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="table-number">Table number</Label>
            <Input
              id="table-number"
              inputMode="numeric"
              value={number}
              aria-invalid={validNumber === null}
              onChange={(event) => setNumber(event.target.value.trim())}
            />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="table-seats">Seats</Label>
            <Input
              id="table-seats"
              inputMode="numeric"
              value={seats}
              aria-invalid={validSeats === null}
              onChange={(event) => setSeats(event.target.value.trim())}
            />
          </div>
          <div className="flex flex-col gap-1.5 sm:col-span-2">
            <Label htmlFor="table-area">Area (optional)</Label>
            <Input
              id="table-area"
              maxLength={LONGEST_AREA}
              placeholder="Terrace, upstairs…"
              value={area}
              onChange={(event) => setArea(event.target.value)}
            />
          </div>
        </div>
        <DialogFooter>
          <Button type="button" variant="outline" disabled={save.isPending} onClick={onClose}>
            Cancel
          </Button>
          <Button
            type="button"
            disabled={validNumber === null || validSeats === null || save.isPending}
            onClick={handleSave}
          >
            {save.isPending ? <Loader2 className="animate-spin" /> : null}
            Save table
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
