import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { BookingStatusBadge } from "@/components/bookings/booking-status-badge";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { OCCASION_LABELS, formatBookingTime } from "@/lib/bookings/status";
import type { VendorBooking } from "@/lib/bookings/types";

const VISIBLE_DISHES = 3;

function BookingDishes({ items }: { items: VendorBooking["items"] }) {
  if (items.length === 0) {
    return <span className="text-muted-foreground">—</span>;
  }
  const hidden = items.length - VISIBLE_DISHES;
  return (
    <div className="flex items-center -space-x-2">
      {items.slice(0, VISIBLE_DISHES).map((item, index) => (
        <ProductThumbnail key={index} url={item.imageUrl} className="size-8 border-2 border-background" />
      ))}
      {hidden > 0 ? (
        <span className="flex size-8 items-center justify-center rounded-md border-2 border-background bg-muted text-xs font-medium">
          +{hidden}
        </span>
      ) : null}
    </div>
  );
}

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
            <TableHead>Dishes</TableHead>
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
                <BookingDishes items={booking.items} />
              </TableCell>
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
