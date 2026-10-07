import type { Money } from "@/lib/menu/money";
import type { BookingStatus } from "./booking-status";
import type { Occasion } from "./occasion";
import type { BookingItem } from "./booking-item";

export type VendorBooking = {
  id: string;
  locationId: string;
  locationName: string;
  startsAt: string;
  partySize: number;
  occasion: Occasion;
  note: string | null;
  contactPhone: string;
  status: BookingStatus;
  reason: string | null;
  items: BookingItem[];
  estimatedTotal: Money;
  respondedAt: string | null;
  createdAt: string;
};
