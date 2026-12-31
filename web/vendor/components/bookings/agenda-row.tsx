import { AttendanceBadge } from "@/components/bookings/attendance-badge";
import { describeClient, describePurpose } from "@/lib/bookings/client-words";
import { bookingStub } from "@/lib/bookings/stub";
import { listTables } from "@/lib/bookings/tables";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

type AgendaRowProps = { booking: VendorBooking; onSelect: (booking: VendorBooking) => void };

export function AgendaRow({ booking, onSelect }: AgendaRowProps) {
  return (
    <button
      type="button"
      onClick={() => onSelect(booking)}
      className="flex w-full items-center gap-4 px-4 py-3 text-left outline-none hover:bg-muted/50 focus-visible:ring-[3px] focus-visible:ring-ring/50"
    >
      <span className="font-mono text-sm font-medium tabular-nums">{bookingStub(booking.startsAt).time}</span>
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm font-medium">{describeClient(booking)}</span>
        <span className="block truncate text-xs text-muted-foreground">
          {booking.partySize} {booking.partySize === 1 ? "guest" : "guests"} · {describePurpose(booking)}
        </span>
      </span>
      <span className="text-sm text-muted-foreground">{booking.tables.length > 0 ? listTables(booking.tables) : "No table"}</span>
      <AttendanceBadge booking={booking} />
    </button>
  );
}
