"use client";

import { useState } from "react";
import { X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { formatDay } from "@/lib/bookings/day";

type ClosedDaysFieldProps = { days: string[]; onChange: (days: string[]) => void };

export function ClosedDaysField({ days, onChange }: ClosedDaysFieldProps) {
  const [day, setDay] = useState("");

  function handleAdd() {
    onChange([...new Set([...days, day])].sort());
    setDay("");
  }

  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor="closed-day">Days without bookings</Label>
      <div className="flex gap-2">
        <Input id="closed-day" type="date" className="w-44" value={day} onChange={(event) => setDay(event.target.value)} />
        <Button type="button" variant="outline" disabled={day === ""} onClick={handleAdd}>
          Add this day
        </Button>
      </div>
      {days.length > 0 ? (
        <ul className="flex flex-wrap gap-2">
          {days.map((closed) => (
            <li key={closed} className="flex items-center gap-1 rounded-full border bg-muted/40 py-1 pr-1 pl-3 text-sm">
              {formatDay(closed)}
              <Button
                type="button"
                size="icon"
                variant="ghost"
                className="size-6 rounded-full"
                aria-label={`Remove ${formatDay(closed)}`}
                onClick={() => onChange(days.filter((known) => known !== closed))}
              >
                <X className="size-3.5" />
              </Button>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}
