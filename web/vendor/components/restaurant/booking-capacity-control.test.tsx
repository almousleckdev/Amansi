import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { BookingCapacityControl, describeBookingCapacity, isValidCapacity } from "./booking-capacity-control";
import { clientFetch } from "@/lib/api/client";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const mockedFetch = vi.mocked(clientFetch);

function location(capacity: number): RestaurantLocation {
  return {
    id: "loc-1",
    name: "ACI 2000",
    address: "Rue 1",
    city: "Bamako",
    province: "District",
    latitude: 12.6,
    longitude: -8,
    status: "OPEN",
    deliveryRadiusMeters: 3000,
    bookingCapacityPerSlot: capacity,
    openingHours: [],
  };
}

function renderControl(capacity: number, canManage = true) {
  const queryClient = new QueryClient({ defaultOptions: { mutations: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <BookingCapacityControl location={location(capacity)} canManage={canManage} />
    </QueryClientProvider>,
  );
}

describe("capacity helpers", () => {
  it("describes whether the location takes bookings", () => {
    expect(describeBookingCapacity(0)).toBe("Not taking table bookings");
    expect(describeBookingCapacity(40)).toBe("Seats 40 guests per hour for bookings");
  });

  it.each(["0", "1", "40", "500"])("accepts %s", (value) => expect(isValidCapacity(value)).toBe(true));
  it.each(["", "-1", "501", "4.5", "abc", "1e3"])("rejects %s", (value) => expect(isValidCapacity(value)).toBe(false));
});

describe("BookingCapacityControl", () => {
  beforeEach(() => {
    mockedFetch.mockReset();
    vi.mocked(toast.success).mockReset();
    vi.mocked(toast.error).mockReset();
  });

  it("shows only a description to someone who cannot manage locations", () => {
    renderControl(40, false);

    expect(screen.getByText("Seats 40 guests per hour for bookings")).toBeInTheDocument();
    expect(screen.queryByRole("textbox")).not.toBeInTheDocument();
  });

  it("starts with the current capacity and nothing to save", () => {
    renderControl(40);

    expect(screen.getByRole("textbox")).toHaveValue("40");
    expect(screen.getByRole("button", { name: "Save" })).toBeDisabled();
  });

  it("saves a changed capacity", async () => {
    mockedFetch.mockResolvedValue(location(25));
    renderControl(0);

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "25" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() =>
      expect(mockedFetch).toHaveBeenCalledWith("/api/restaurant/locations/loc-1/booking-capacity", {
        method: "PUT",
        body: { capacityPerSlot: 25 },
      }),
    );
    await waitFor(() => expect(toast.success).toHaveBeenCalledWith("Booking capacity updated."));
  });

  it("blocks a value outside the limits", () => {
    renderControl(10);

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "501" } });

    expect(screen.getByRole("button", { name: "Save" })).toBeDisabled();
    expect(screen.getByText("Enter a whole number from 0 to 500.")).toBeInTheDocument();
  });

  it("shows the server's message when saving fails", async () => {
    mockedFetch.mockRejectedValue(new ApiError({ status: 403, detail: "Not allowed" }));
    renderControl(10);

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "12" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Not allowed"));
  });
});
