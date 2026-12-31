"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Loader2 } from "lucide-react";
import { toast } from "sonner";
import { FreeTimePicker } from "@/components/bookings/free-time-picker";
import { TablesSection } from "@/components/bookings/tables-section";
import { useBookingChange } from "@/components/bookings/use-booking-change";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { addBooking } from "@/lib/bookings/actions";
import { LONGEST_GUEST_NAME, MOST_GUESTS, isCompletePhone, lastBookableDay, operatingDay } from "@/lib/bookings/guest-booking-limits";
import { BOOKINGS_KEY, fetchFreeTables, fetchFreeTimes } from "@/lib/bookings/queries";
import type { TableChoice } from "@/lib/bookings/table-choice";
import { parseWhole } from "@/lib/restaurant/booking-setup-limits";

type AddBookingDialogProps = {
  locationId: string;
  initialDay: string | null;
  onAdded: (day: string) => void;
  onClose: () => void;
};

export function AddBookingDialog({ locationId, initialDay, onAdded, onClose }: AddBookingDialogProps) {
  const [requestId] = useState(() => crypto.randomUUID());
  const [now] = useState(() => new Date());
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [guests, setGuests] = useState("2");
  const [day, setDay] = useState(() => {
    const today = operatingDay(now);
    return initialDay !== null && initialDay > today ? initialDay : today;
  });
  const [time, setTime] = useState<string | null>(null);
  const [chosen, setChosen] = useState<TableChoice[] | null>(null);

  const partySize = parseWhole(guests, 1, MOST_GUESTS);
  const validDay = day >= operatingDay(now) && day <= lastBookableDay(now);
  const times = useQuery({
    queryKey: [...BOOKINGS_KEY, "free-times", locationId, day, partySize],
    queryFn: () => fetchFreeTimes(locationId, day, partySize ?? 1),
    enabled: partySize !== null && validDay,
  });
  const tables = useQuery({
    queryKey: [...BOOKINGS_KEY, "free-tables", locationId, day, time, partySize],
    queryFn: () => fetchFreeTables(locationId, day, time ?? "", partySize ?? 1),
    enabled: partySize !== null && validDay && time !== null,
  });
  const add = useBookingChange(addBooking, () => {
    toast.success("Booking added.");
    onAdded(day);
    onClose();
  });

  const choices = time === null ? [] : (tables.data ?? []);
  const complete = name.trim() !== "" && isCompletePhone(phone) && partySize !== null && validDay && time !== null;

  function handleAdd() {
    if (!complete) return;
    add.mutate({
      requestId,
      locationId,
      date: day,
      time,
      partySize,
      name: name.trim(),
      contactPhone: phone,
      tableIds: chosen?.map((table) => table.id),
    });
  }

  return (
    <Dialog open onOpenChange={(next) => !next && onClose()}>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-xl">
        <DialogHeader>
          <DialogTitle>Add a booking</DialogTitle>
          <DialogDescription>
            For a customer who calls or walks in. Naddina sends them no message. Their name and number are erased 30 days
            later.
          </DialogDescription>
        </DialogHeader>
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="guest-name">Customer name</Label>
            <Input
              id="guest-name"
              maxLength={LONGEST_GUEST_NAME}
              value={name}
              onChange={(event) => setName(event.target.value)}
            />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="guest-phone">Customer phone</Label>
            <PhoneNumberField id="guest-phone" value={phone} onChange={setPhone} />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="guest-day">Booking day</Label>
            <Input
              id="guest-day"
              type="date"
              min={operatingDay(now)}
              max={lastBookableDay(now)}
              value={day}
              aria-invalid={!validDay}
              onChange={(event) => {
                setDay(event.target.value);
                setTime(null);
                setChosen(null);
              }}
            />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="guest-count">Guests</Label>
            <Input
              id="guest-count"
              inputMode="numeric"
              value={guests}
              aria-invalid={partySize === null}
              onChange={(event) => {
                setGuests(event.target.value.trim());
                setChosen(null);
              }}
            />
          </div>
        </div>
        {partySize !== null && validDay ? (
          <FreeTimePicker
            times={times.data}
            failed={times.isError}
            selected={time}
            onSelect={(next) => {
              setTime(next);
              setChosen(null);
            }}
            onRetry={() => void times.refetch()}
          />
        ) : null}
        <TablesSection
          key={`${day} ${time} ${guests}`}
          tables={chosen ?? choices.filter((choice) => choice.proposed)}
          choices={choices}
          partySize={partySize ?? 1}
          emptyLabel="No free table at that time"
          pending={false}
          onConfirm={(picked, done) => {
            setChosen(picked);
            done();
          }}
        />
        <DialogFooter>
          <Button type="button" variant="outline" disabled={add.isPending} onClick={onClose}>
            Cancel
          </Button>
          <Button type="button" disabled={!complete || add.isPending} onClick={handleAdd}>
            {add.isPending ? <Loader2 className="animate-spin" /> : null}
            Add booking
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
