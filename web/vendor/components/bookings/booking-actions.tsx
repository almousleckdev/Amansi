"use client";

import { RespondActions, type ActionSpec } from "@/components/actions/respond-actions";
import { useAuth } from "@/components/providers/auth-provider";
import { runBookingAction } from "@/lib/bookings/actions";
import { BOOKINGS_KEY } from "@/lib/bookings/queries";
import { BOOKING_ACTION_LABELS, actionRequiresReason, availableActions } from "@/lib/bookings/status";
import type { BookingAction } from "@/lib/bookings/booking-action";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

const SUCCESS_MESSAGES: Record<BookingAction, string> = {
  accept: "Booking accepted.",
  decline: "Booking declined.",
  cancel: "Booking cancelled.",
};

const REASON_DIALOGS: Partial<Record<BookingAction, { title: string; confirmLabel: string }>> = {
  decline: { title: "Decline this booking", confirmLabel: "Decline booking" },
  cancel: { title: "Cancel this booking", confirmLabel: "Confirm cancellation" },
};

function specOf(action: BookingAction): ActionSpec<BookingAction> {
  return {
    action,
    label: BOOKING_ACTION_LABELS[action],
    destructive: actionRequiresReason(action),
    reasonDialog: REASON_DIALOGS[action],
  };
}

type BookingActionsProps = {
  booking: VendorBooking;
  onDone: () => void;
};

export function BookingActions({ booking, onDone }: BookingActionsProps) {
  return (
    <RespondActions
      specs={availableActions(booking.status).map(specOf)}
      run={(action, reason) => runBookingAction(booking.id, action, reason)}
      successMessages={SUCCESS_MESSAGES}
      queryKey={BOOKINGS_KEY}
      canUpdate={useAuth().can("BOOKING_UPDATE")}
      readOnlyMessage="You can view bookings but not change them."
      changedMessage="This booking was just changed, refreshed."
      failureMessage="Could not update the booking."
      onDone={onDone}
    />
  );
}
