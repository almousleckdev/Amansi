import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { BookingStatusBadge } from "@/components/bookings/booking-status-badge";
import { OCCASION_LABELS, formatBookingTime } from "@/lib/bookings/status";
import type { VendorBooking } from "@/lib/bookings/types";

type BookingListProps = {
  bookings: VendorBooking[];
  onSelect: (booking: VendorBooking) => void;
};

export function BookingList({ bookings, onSelect }: BookingListProps) {
  return (
    <div className="rounded-lg border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>When</TableHead>
            <TableHead>Location</TableHead>
            <TableHead>Guests</TableHead>
            <TableHead>Occasion</TableHead>
            <TableHead>Contact</TableHead>
            <TableHead>Status</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {bookings.map((booking) => (
            <TableRow key={booking.id} className="cursor-pointer" onClick={() => onSelect(booking)}>
              <TableCell className="font-medium">{formatBookingTime(booking.startsAt)}</TableCell>
              <TableCell>{booking.locationName}</TableCell>
              <TableCell>{booking.partySize}</TableCell>
              <TableCell className="text-muted-foreground">{OCCASION_LABELS[booking.occasion]}</TableCell>
              <TableCell>{booking.contactPhone}</TableCell>
              <TableCell>
                <BookingStatusBadge status={booking.status} />
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
