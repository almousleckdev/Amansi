import { BookingCard } from "@/components/bookings/booking-card";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

type BookingListProps = {
  bookings: VendorBooking[];
  onSelect: (booking: VendorBooking) => void;
};

export function BookingList({ bookings, onSelect }: BookingListProps) {
  return (
    <div className="grid gap-4 lg:grid-cols-2 2xl:grid-cols-3">
      {bookings.map((booking) => (
        <BookingCard key={booking.id} booking={booking} onSelect={onSelect} />
      ))}
    </div>
  );
}
