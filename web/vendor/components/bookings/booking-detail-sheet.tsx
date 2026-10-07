"use client";

import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { BookingActions } from "@/components/bookings/booking-actions";
import { BookingStatusBadge } from "@/components/bookings/booking-status-badge";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { formatMoney } from "@/lib/menu/format";
import { OCCASION_LABELS, formatBookingTime } from "@/lib/bookings/status";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

type BookingDetailSheetProps = {
  booking: VendorBooking | null;
  onClose: () => void;
};

export function BookingDetailSheet({ booking, onClose }: BookingDetailSheetProps) {
  if (booking === null) {
    return null;
  }

  return (
    <Sheet open onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{formatBookingTime(booking.startsAt)}</SheetTitle>
          <SheetDescription>{booking.locationName}</SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-6 px-4 pb-6">
          <div>
            <BookingStatusBadge status={booking.status} />
          </div>

          {booking.reason ? (
            <div className="rounded-lg border bg-muted/40 p-3">
              <p className="text-xs font-medium text-muted-foreground">Reason</p>
              <p className="text-sm">{booking.reason}</p>
            </div>
          ) : null}

          <div className="grid grid-cols-2 gap-3 rounded-lg border p-3 text-sm">
            <div>
              <p className="text-xs font-medium text-muted-foreground">Guests</p>
              <p className="font-medium">{booking.partySize}</p>
            </div>
            <div>
              <p className="text-xs font-medium text-muted-foreground">Occasion</p>
              <p className="font-medium">{OCCASION_LABELS[booking.occasion]}</p>
            </div>
            <div className="col-span-2">
              <p className="text-xs font-medium text-muted-foreground">Contact phone</p>
              <p className="font-medium">{booking.contactPhone}</p>
            </div>
          </div>

          {booking.note ? (
            <div className="rounded-lg border p-3">
              <p className="text-xs font-medium text-muted-foreground">Special request</p>
              <p className="text-sm">{booking.note}</p>
            </div>
          ) : null}

          {booking.items.length > 0 ? (
            <div className="flex flex-col gap-3">
              <p className="text-xs font-medium text-muted-foreground">Dishes chosen in advance</p>
              {booking.items.map((item, index) => (
                <div key={index} className="flex items-center gap-3 rounded-lg border p-3">
                  <ProductThumbnail url={item.imageUrl} className="size-16 rounded-lg" />
                  <div className="min-w-0 flex-1">
                    <p className="text-sm font-medium">{item.productName}</p>
                    {item.options.length > 0 ? (
                      <p className="text-xs text-muted-foreground">{item.options.map((option) => option.name).join(", ")}</p>
                    ) : null}
                    <p className="text-xs text-muted-foreground">
                      Qty {item.quantity} · {formatMoney(item.unitPrice)} each
                    </p>
                  </div>
                  <p className="text-sm font-medium">{formatMoney(item.lineTotal)}</p>
                </div>
              ))}
              <div className="flex items-center justify-between border-t pt-3">
                <p className="text-sm font-medium">Estimated total</p>
                <p className="text-sm font-medium">{formatMoney(booking.estimatedTotal)}</p>
              </div>
              <p className="text-xs text-muted-foreground">Nothing is paid in advance.</p>
            </div>
          ) : null}

          <BookingActions booking={booking} onDone={onClose} />
        </div>
      </SheetContent>
    </Sheet>
  );
}
