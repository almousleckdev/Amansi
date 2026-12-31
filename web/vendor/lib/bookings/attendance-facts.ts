import type { VendorBooking } from "./vendor-booking";

export type AttendanceFacts = Pick<VendorBooking, "attendance" | "leftAt" | "confirmedByCustomer">;
