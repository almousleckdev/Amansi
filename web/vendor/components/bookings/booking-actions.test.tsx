import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { BookingActions } from "./booking-actions";
import { buildBooking } from "./booking-fixtures";
import { runBookingAction } from "@/lib/bookings/actions";
import type { BookingStatus } from "@/lib/bookings/booking-status";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/bookings/actions", () => ({ runBookingAction: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["BOOKING_UPDATE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const mockedRun = vi.mocked(runBookingAction);

function renderActions(status: BookingStatus = "PENDING", onDone = () => {}) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <BookingActions booking={buildBooking({ status })} onDone={onDone} />
    </QueryClientProvider>,
  );
}

describe("BookingActions", () => {
  beforeEach(() => {
    mockedRun.mockReset();
    vi.mocked(toast.success).mockReset();
    vi.mocked(toast.error).mockReset();
    permissions.clear();
    permissions.add("BOOKING_UPDATE");
  });

  it("offers Accept and Decline for a pending request", () => {
    renderActions("PENDING");
    expect(screen.getByRole("button", { name: "Accept" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Decline" })).toBeInTheDocument();
  });

  it("offers only Cancel booking for an accepted booking", () => {
    renderActions("ACCEPTED");
    expect(screen.getByRole("button", { name: "Cancel booking" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Accept" })).not.toBeInTheDocument();
  });

  it.each(["DECLINED", "CANCELLED"] satisfies BookingStatus[])("offers nothing for a %s booking", (status) => {
    renderActions(status);
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
  });

  it("is read-only without the booking permission", () => {
    permissions.clear();
    renderActions("PENDING");
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
    expect(screen.getByText("You can view bookings but not change them.")).toBeInTheDocument();
  });

  it("accepts without asking for a reason", async () => {
    mockedRun.mockResolvedValue(buildBooking({ status: "ACCEPTED" }));
    const onDone = vi.fn();
    renderActions("PENDING", onDone);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() => expect(mockedRun).toHaveBeenCalledWith("booking-1", "accept", undefined));
    await waitFor(() => expect(toast.success).toHaveBeenCalledWith("Booking accepted."));
    await waitFor(() => expect(onDone).toHaveBeenCalled());
  });

  it("declines only after a reason is given", async () => {
    mockedRun.mockResolvedValue(buildBooking({ status: "DECLINED" }));
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Decline" }));
    expect(mockedRun).not.toHaveBeenCalled();
    expect(screen.getByRole("button", { name: "Decline booking" })).toBeDisabled();

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Complet ce soir" } });
    fireEvent.click(screen.getByRole("button", { name: "Decline booking" }));

    await waitFor(() => expect(mockedRun).toHaveBeenCalledWith("booking-1", "decline", "Complet ce soir"));
  });

  it("cancels an accepted booking with a reason", async () => {
    mockedRun.mockResolvedValue(buildBooking({ status: "CANCELLED" }));
    renderActions("ACCEPTED");

    fireEvent.click(screen.getByRole("button", { name: "Cancel booking" }));
    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Fermeture" } });
    fireEvent.click(screen.getByRole("button", { name: "Confirm cancellation" }));

    await waitFor(() => expect(mockedRun).toHaveBeenCalledWith("booking-1", "cancel", "Fermeture"));
  });

  it("explains a conflict instead of failing", async () => {
    mockedRun.mockRejectedValue(new ApiError({ status: 409, detail: "stale" }));
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("This booking was just changed, refreshed."));
  });

  it("shows the reason the server gives when accepting would overbook the slot", async () => {
    mockedRun.mockRejectedValue(
      new ApiError({ status: 422, detail: "accepting this booking would exceed the seats for that time slot" }),
    );
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() =>
      expect(toast.error).toHaveBeenCalledWith("accepting this booking would exceed the seats for that time slot"),
    );
  });
});
