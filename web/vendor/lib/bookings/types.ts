import type { Money } from "@/lib/menu/types";

export type BookingStatus = "PENDING" | "ACCEPTED" | "DECLINED" | "CANCELLED";

export type BookingView = "REQUESTS" | "UPCOMING" | "HISTORY";

export type BookingAction = "accept" | "decline" | "cancel";

export type Occasion = "DINNER" | "LUNCH" | "BIRTHDAY" | "ANNIVERSARY" | "BUSINESS" | "OTHER";

export type BookingItem = {
  productId: string;
  productName: string;
  imageUrl: string | null;
  options: { id: string; name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};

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

export type BookingPage = { items: VendorBooking[]; page: number; size: number; total: number };

export type BookingCounts = Record<BookingView, number>;
