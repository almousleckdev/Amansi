import type { VendorBooking } from "@/lib/bookings/vendor-booking";

export function buildBooking(overrides: Partial<VendorBooking> = {}): VendorBooking {
  return {
    id: "booking-1",
    locationId: "loc-1",
    locationName: "ACI 2000",
    startsAt: "2026-10-10T19:00:00Z",
    partySize: 4,
    occasion: "BIRTHDAY",
    note: "Un gâteau svp",
    contactPhone: "+22370000001",
    status: "PENDING",
    reason: null,
    unanswered: false,
    addedByRestaurant: false,
    confirmedByCustomer: false,
    items: [],
    extras: [],
    estimatedTotal: { amountMinorUnits: 0, currency: "XOF" },
    respondedAt: null,
    createdAt: "2026-10-04T10:00:00Z",
    endsAt: "2026-10-10T21:00:00Z",
    tables: [],
    attendance: null,
    leftAt: null,
    customer: null,
    attendanceActions: [],
    ...overrides,
  };
}
