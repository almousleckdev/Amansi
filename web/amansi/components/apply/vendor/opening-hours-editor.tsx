"use client";

import { Copy } from "lucide-react";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { closesNextDay } from "@/lib/apply/vendor/closes-next-day";
import type { DayHours } from "@/lib/apply/vendor/day-hours";
import { ActionButton } from "../shared/action-button";

const TIME_INPUT =
  "rounded-xl border border-line bg-white px-3 py-2 text-[15px] outline-none transition focus:border-forest-700 focus:ring-4 focus:ring-forest-700/15";

type OpeningHoursEditorProps = {
  copy: ApplicationCopy["vendor"]["location"]["hours"];
  days: ApplicationCopy["days"];
  value: DayHours[];
  errors?: (string | undefined)[];
  onChange: (value: DayHours[]) => void;
};

export function OpeningHoursEditor({ copy, days, value, errors, onChange }: OpeningHoursEditorProps) {
  function update(index: number, patch: Partial<DayHours>) {
    onChange(value.map((day, position) => (position === index ? { ...day, ...patch } : day)));
  }

  function applyFirstOpenDayToAll() {
    const source = value.find((day) => day.isOpen);
    if (!source) return;
    onChange(value.map((day) => ({ ...day, isOpen: true, opensAt: source.opensAt, closesAt: source.closesAt })));
  }

  return (
    <fieldset className="rounded-2xl border border-line bg-white p-4 sm:p-5">
      <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
        <legend className="text-sm font-semibold text-forest-950">{copy.title}</legend>
        <ActionButton type="button" variant="outline" className="!px-4 !py-2 text-sm" onClick={applyFirstOpenDayToAll}>
          <Copy aria-hidden className="size-3.5" />
          {copy.applyAll}
        </ActionButton>
      </div>
      <ul className="divide-y divide-line">
        {value.map((day, index) => {
          const dayName = days[day.day];
          return (
            <li key={day.day} className="flex flex-wrap items-center gap-3 py-3">
              <button
                type="button"
                role="switch"
                aria-checked={day.isOpen}
                aria-label={fillTemplate(copy.open, { day: dayName })}
                onClick={() => update(index, { isOpen: !day.isOpen })}
                className={`relative h-6 w-11 shrink-0 rounded-full transition ${day.isOpen ? "bg-forest-900" : "bg-forest-200"}`}
              >
                <span className={`absolute left-0.5 top-0.5 size-5 rounded-full bg-white shadow transition-transform ${day.isOpen ? "translate-x-5" : ""}`} />
              </button>
              <span className="w-28 text-[15px] font-semibold text-forest-950">{dayName}</span>
              {day.isOpen ? (
                <div className="flex flex-wrap items-center gap-2">
                  <input
                    type="time"
                    value={day.opensAt}
                    onChange={(event) => update(index, { opensAt: event.target.value })}
                    aria-label={fillTemplate(copy.opensAt, { day: dayName })}
                    className={TIME_INPUT}
                  />
                  <span className="text-sm text-muted">{copy.to}</span>
                  <input
                    type="time"
                    value={day.closesAt}
                    onChange={(event) => update(index, { closesAt: event.target.value })}
                    aria-label={fillTemplate(copy.closesAt, { day: dayName })}
                    className={TIME_INPUT}
                  />
                  {closesNextDay(day.opensAt, day.closesAt) ? <span className="text-xs font-medium text-muted">{copy.nextDay}</span> : null}
                </div>
              ) : (
                <span className="text-sm text-muted">{copy.closed}</span>
              )}
              {errors?.[index] ? (
                <p role="alert" className="w-full text-sm font-medium text-clay-500">
                  {errors[index]}
                </p>
              ) : null}
            </li>
          );
        })}
      </ul>
    </fieldset>
  );
}
