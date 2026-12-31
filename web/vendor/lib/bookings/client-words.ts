import { OCCASION_LABELS } from "./status";
import type { VendorBooking } from "./vendor-booking";

export function detailsErased(booking: VendorBooking): boolean {
  return booking.addedByRestaurant && !booking.customer?.name;
}

export function phoneOf(booking: VendorBooking): string {
  return detailsErased(booking) ? "Erased after 30 days" : booking.contactPhone;
}

export function describeClient(booking: VendorBooking): string {
  return booking.customer?.name ?? phoneOf(booking);
}

export function describePurpose(booking: VendorBooking): string {
  return booking.addedByRestaurant ? "Added by the restaurant" : OCCASION_LABELS[booking.occasion];
}
