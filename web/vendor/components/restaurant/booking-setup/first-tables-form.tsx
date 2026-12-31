"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { SetupSection } from "@/components/restaurant/booking-setup/setup-section";
import { useSetupChange } from "@/components/restaurant/booking-setup/use-setup-change";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { diningTablesKey, startTables } from "@/lib/restaurant/booking-setup";
import { MOST_FIRST_TABLES, parseWhole } from "@/lib/restaurant/booking-setup-limits";
import type { FirstTables } from "@/lib/restaurant/first-tables";

const SIZES: { field: keyof FirstTables; seats: number }[] = [
  { field: "tablesOfTwo", seats: 2 },
  { field: "tablesOfFour", seats: 4 },
  { field: "tablesOfEight", seats: 8 },
];

export function FirstTablesForm({ locationId }: { locationId: string }) {
  const [values, setValues] = useState({ tablesOfTwo: "0", tablesOfFour: "0", tablesOfEight: "0" });
  const start = useSetupChange({
    send: (tables: FirstTables) => startTables(locationId, tables),
    queryKey: diningTablesKey(locationId),
    saved: "Tables saved.",
  });

  const counts = SIZES.map(({ field }) => parseWhole(values[field], 0, MOST_FIRST_TABLES));
  const [ofTwo, ofFour, ofEight] = counts;
  const total = (ofTwo ?? 0) + (ofFour ?? 0) + (ofEight ?? 0);
  const valid = !counts.includes(null) && total <= MOST_FIRST_TABLES;

  return (
    <SetupSection
      title="Your tables"
      description="How many tables do you have? Customers can book once your tables are saved. You can change each one later."
    >
      <div className="grid gap-3 sm:grid-cols-3">
        {SIZES.map(({ field, seats }) => (
          <div key={field} className="flex flex-col gap-1.5">
            <Label htmlFor={field}>Tables for {seats}</Label>
            <Input
              id={field}
              inputMode="numeric"
              value={values[field]}
              onChange={(event) => setValues({ ...values, [field]: event.target.value.trim() })}
            />
          </div>
        ))}
      </div>
      {valid ? null : (
        <p className="text-sm text-destructive">Enter whole numbers, {MOST_FIRST_TABLES} tables at most.</p>
      )}
      <Button
        type="button"
        className="self-start"
        disabled={!valid || total === 0 || start.isPending}
        onClick={() =>
          start.mutate({ tablesOfTwo: ofTwo ?? 0, tablesOfFour: ofFour ?? 0, tablesOfEight: ofEight ?? 0 })
        }
      >
        {start.isPending ? <Loader2 className="animate-spin" /> : null}
        Save my tables
      </Button>
    </SetupSection>
  );
}
