"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { ClosedDaysField } from "@/components/restaurant/booking-setup/closed-days-field";
import { RuleSelect } from "@/components/restaurant/booking-setup/rule-select";
import { SetupSection } from "@/components/restaurant/booking-setup/setup-section";
import { useSetupChange } from "@/components/restaurant/booking-setup/use-setup-change";
import { Button } from "@/components/ui/button";
import { bookingSettingsKey, saveBookingSettings } from "@/lib/restaurant/booking-setup";
import { LARGEST_PARTY_CHOICES, NOTICE_CHOICES, VISIT_CHOICES, describeVisit } from "@/lib/restaurant/booking-setup-limits";
import type { BookingSettings } from "@/lib/restaurant/booking-settings";

export function BookingRulesForm({ locationId, saved }: { locationId: string; saved: BookingSettings }) {
  const [settings, setSettings] = useState(saved);
  const save = useSetupChange({
    send: (changed: BookingSettings) => saveBookingSettings(locationId, changed),
    queryKey: bookingSettingsKey(locationId),
    saved: "Booking rules saved.",
  });
  const change = (changed: Partial<BookingSettings>) => setSettings({ ...settings, ...changed });

  return (
    <SetupSection
      title="Rules"
      description="Turning bookings off or closing a day stops new requests only. Accepted bookings stay."
    >
      <label className="flex items-center gap-2 text-sm font-medium">
        <input
          type="checkbox"
          className="size-4 accent-primary"
          checked={settings.acceptsBookings}
          onChange={(event) => change({ acceptsBookings: event.target.checked })}
        />
        Accept table bookings
      </label>
      <div className="grid gap-4 sm:grid-cols-3">
        <RuleSelect
          id="visit-length"
          label="Length of a booking"
          value={settings.visitMinutes}
          choices={VISIT_CHOICES}
          describe={describeVisit}
          onChange={(visitMinutes) => change({ visitMinutes })}
        />
        <RuleSelect
          id="min-notice"
          label="Book at the latest"
          value={settings.minNoticeHours}
          choices={NOTICE_CHOICES}
          describe={(hours) => `${hours} h before`}
          onChange={(minNoticeHours) => change({ minNoticeHours })}
        />
        <RuleSelect
          id="largest-party"
          label="Largest group"
          value={settings.largestParty}
          choices={LARGEST_PARTY_CHOICES}
          describe={(guests) => `${guests} guests`}
          onChange={(largestParty) => change({ largestParty })}
        />
      </div>
      <ClosedDaysField days={settings.closedDays} onChange={(closedDays) => change({ closedDays })} />
      <Button
        type="button"
        className="self-start"
        disabled={save.isPending || JSON.stringify(settings) === JSON.stringify(saved)}
        onClick={() => save.mutate(settings)}
      >
        {save.isPending ? <Loader2 className="animate-spin" /> : null}
        Save rules
      </Button>
    </SetupSection>
  );
}
