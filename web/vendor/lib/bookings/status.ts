import type { BookingAction } from "./booking-action";
import type { BookingStatus } from "./booking-status";
import type { BookingView } from "./booking-view";
import type { Occasion } from "./occasion";

export const BOOKING_VIEWS: BookingView[] = ["REQUESTS", "UPCOMING", "HISTORY"];

export const BOOKING_VIEW_LABELS: Record<BookingView, string> = {
  REQUESTS: "Requests",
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

export function availableActions(status: BookingStatus): BookingAction[] {
  switch (status) {
    case "PENDING":
      return ["accept", "decline"];
    case "ACCEPTED":
      return ["cancel"];
    default:
      return [];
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
