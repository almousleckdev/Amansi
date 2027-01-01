"use client";

import { useQuery } from "@tanstack/react-query";
import { TablesSection } from "@/components/bookings/tables-section";
import { useBookingChange } from "@/components/bookings/use-booking-change";
import { useAuth } from "@/components/providers/auth-provider";
import { moveBooking } from "@/lib/bookings/actions";
import { BOOKINGS_KEY, fetchTableChoices } from "@/lib/bookings/queries";
import { mayChangeTables } from "@/lib/bookings/status";
import type { TableChoice } from "@/lib/bookings/table-choice";
import type { TableMove } from "@/lib/bookings/table-move";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

type BookingTablesProps = {
  booking: VendorBooking;
  chosen: TableChoice[] | null;
  onChosen: (tables: TableChoice[]) => void;
  onChanged: (booking: VendorBooking) => void;
};

export function BookingTables({ booking, chosen, onChosen, onChanged }: BookingTablesProps) {
  const canChange = useAuth().can("BOOKING_UPDATE") && mayChangeTables(booking, new Date());
  const accepted = booking.status === "ACCEPTED";
  const choices = useQuery({
    queryKey: [...BOOKINGS_KEY, "tables", booking.id],
    queryFn: () => fetchTableChoices(booking.id),
    enabled: canChange,
  });
  const move = useBookingChange((change: TableMove) => moveBooking(booking.id, change), onChanged);

  const known = canChange ? (choices.data ?? []) : [];
  const tables = chosen ?? (accepted ? booking.tables : known.filter((choice) => choice.proposed));

  function handleConfirm(picked: TableChoice[], done: () => void, message?: string) {
    if (accepted) {
      move.mutate(
        { tableIds: picked.map((table) => table.id), message },
        { onSuccess: done },
      );
      return;
    }
    onChosen(picked);
    done();
  }

  return (
    <TablesSection
      tables={tables}
      choices={known}
      partySize={booking.partySize}
      emptyLabel={accepted ? "No table" : "No free table at that time"}
      pending={move.isPending}
      customerIsTold={accepted && !booking.addedByRestaurant}
      onConfirm={handleConfirm}
    />
  );
}
