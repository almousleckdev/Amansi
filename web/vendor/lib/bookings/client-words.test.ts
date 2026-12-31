import { describe, expect, it } from "vitest";
import { buildBooking } from "@/components/bookings/booking-fixtures";
import { describeClient, describePurpose, phoneOf } from "./client-words";

describe("the client of a booking", () => {
  it("is named, or known by phone", () => {
    expect(describeClient(buildBooking({ customer: { name: "Aminata", avatarUrl: null } }))).toBe("Aminata");
    expect(describeClient(buildBooking())).toBe("+22370000001");
    expect(describePurpose(buildBooking())).toBe("Birthday");
  });

  it("is never shown by a placeholder number once the details are erased", () => {
    const erased = buildBooking({ addedByRestaurant: true, contactPhone: "+99900000000000" });

    expect(describeClient(erased)).toBe("Erased after 30 days");
    expect(phoneOf(erased)).toBe("Erased after 30 days");
    expect(describePurpose(erased)).toBe("Added by the restaurant");
  });
});
