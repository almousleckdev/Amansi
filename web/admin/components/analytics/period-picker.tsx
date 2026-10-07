"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { MAX_PERIOD_DAYS, PERIOD_PRESETS, formatPeriod, isValidPeriod, matchingPreset, presetPeriod, todayIso } from "@/lib/analytics/period-dates";
import { type Period } from "@/lib/analytics/period";

type PeriodPickerProps = {
  period: Period;
  onChange: (period: Period) => void;
};

export function PeriodPicker({ period, onChange }: PeriodPickerProps) {
  const active = matchingPreset(period);
  const [customOpen, setCustomOpen] = useState(active === "custom");
  const [draft, setDraft] = useState<Period>(period);
  const draftIsValid = isValidPeriod(draft);

  function choose(preset: (typeof PERIOD_PRESETS)[number]["id"]) {
    setCustomOpen(false);
    onChange(presetPeriod(preset));
  }

  return (
    <div className="flex flex-col items-start gap-2 sm:items-end">
      <div className="flex flex-wrap items-center gap-1 rounded-lg border bg-card p-1" role="group" aria-label="Period">
        {PERIOD_PRESETS.map((preset) => (
          <Button
            key={preset.id}
            type="button"
            size="sm"
            variant={!customOpen && active === preset.id ? "default" : "ghost"}
            aria-pressed={!customOpen && active === preset.id}
            onClick={() => choose(preset.id)}
          >
            {preset.label}
          </Button>
        ))}
        <Button
          type="button"
          size="sm"
          variant={customOpen || active === "custom" ? "default" : "ghost"}
          aria-pressed={customOpen || active === "custom"}
          onClick={() => {
            setDraft(period);
            setCustomOpen(true);
          }}
        >
          Custom
        </Button>
      </div>
      {customOpen ? (
        <form
          className="flex flex-wrap items-end gap-2"
          onSubmit={(event) => {
            event.preventDefault();
            if (draftIsValid) onChange(draft);
          }}
        >
          <div className="flex flex-col gap-1">
            <Label htmlFor="period-from" className="text-xs text-muted-foreground">
              From
            </Label>
            <Input
              id="period-from"
              type="date"
              value={draft.from}
              max={draft.to}
              onChange={(event) => setDraft({ ...draft, from: event.target.value })}
              className="h-8 w-36"
            />
          </div>
          <div className="flex flex-col gap-1">
            <Label htmlFor="period-to" className="text-xs text-muted-foreground">
              To
            </Label>
            <Input
              id="period-to"
              type="date"
              value={draft.to}
              min={draft.from}
              max={todayIso()}
              onChange={(event) => setDraft({ ...draft, to: event.target.value })}
              className="h-8 w-36"
            />
          </div>
          <Button type="submit" size="sm" disabled={!draftIsValid}>
            Apply
          </Button>
          {!draftIsValid ? (
            <p className="basis-full text-xs text-destructive">Pick a start before the end, at most {MAX_PERIOD_DAYS} days apart.</p>
          ) : null}
        </form>
      ) : null}
      <p className="text-xs text-muted-foreground tabular-nums">{formatPeriod(period)}</p>
    </div>
  );
}
