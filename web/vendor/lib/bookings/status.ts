import type { BookingAction } from "./booking-action";
import type { BookingStatus } from "./booking-status";
import type { BookingTab } from "./booking-tab";
import type { Occasion } from "./occasion";
import type { VendorBooking } from "./vendor-booking";

export const BOOKING_TABS: BookingTab[] = ["REQUESTS", "AGENDA", "UPCOMING", "HISTORY"];

export const BOOKING_TAB_LABELS: Record<BookingTab, string> = {
  REQUESTS: "Requests",
  AGENDA: "Day agenda",
  UPCOMING: "Upcoming",
  HISTORY: "History",
};

export const BOOKING_STATUS_LABELS: Record<BookingStatus, string> = {
  PENDING: "Awaiting answer",
  ACCEPTED: "Accepted",
  DECLINED: "Declined",
  CANCELLED: "Cancelled",
};

export const OCCASION_LABELS: Record<Occasion, string> = {
  DINNER: "Dinner",
  LUNCH: "Lunch",
  BIRTHDAY: "Birthday",
  ANNIVERSARY: "Anniversary",
  BUSINESS: "Business",
  OTHER: "Other",
};

export const BOOKING_ACTION_LABELS: Record<BookingAction, string> = {
  accept: "Accept",
  decline: "Decline",
  cancel: "Cancel booking",
};

export function bookingStatusVariant(status: BookingStatus): "default" | "secondary" | "destructive" | "outline" {
  switch (status) {
    case "PENDING":
      return "default";
    case "ACCEPTED":
      return "secondary";
    case "DECLINED":
    case "CANCELLED":
      return "destructive";
  }
}

function isStillToCome(booking: VendorBooking, now: Date): boolean {
  return new Date(booking.startsAt) > now;
}

export function availableActions(booking: VendorBooking, now: Date): BookingAction[] {
  if (!isStillToCome(booking, now) || booking.attendance !== null) {
    return [];
  }
  switch (booking.status) {
    case "PENDING":
      return ["accept", "decline"];
    case "ACCEPTED":
      return ["cancel"];
    default:
      return [];
  }
}

export function mayChangeTables(booking: VendorBooking, now: Date): boolean {
  switch (booking.status) {
    case "PENDING":
      return isStillToCome(booking, now);
    case "ACCEPTED": {
      const keepsItsTable = booking.attendance !== "NO_SHOW" && booking.leftAt === null;
      return isStillToCome(booking, now) || (keepsItsTable && booking.attendanceActions.length > 0);
    }
    default:
      return false;
  }
}

export function actionRequiresReason(action: BookingAction): boolean {
  return action === "decline" || action === "cancel";
}

export function formatBookingTime(iso: string): string {
  return new Date(iso).toLocaleString("en-GB", {
    weekday: "short",
    day: "numeric",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
    timeZone: "Africa/Bamako",
  });
}
