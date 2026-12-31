import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { BookingActions } from "./booking-actions";
import { buildBooking } from "./booking-fixtures";
import { acceptBooking, refuseBooking } from "@/lib/bookings/actions";
import type { BookingStatus } from "@/lib/bookings/booking-status";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/bookings/actions", () => ({ acceptBooking: vi.fn(), refuseBooking: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["BOOKING_UPDATE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const mockedAccept = vi.mocked(acceptBooking);
const mockedRefuse = vi.mocked(refuseBooking);

function renderActions(status: BookingStatus = "PENDING", onDone = () => {}, tableIds: string[] | null = null) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <BookingActions booking={buildBooking({ status })} tableIds={tableIds} onDone={onDone} />
    </QueryClientProvider>,
  );
}

describe("BookingActions", () => {
  beforeEach(() => {
    vi.useFakeTimers({ now: new Date("2026-10-08T12:00:00Z"), toFake: ["Date"] });
    mockedAccept.mockReset();
    mockedRefuse.mockReset();
    vi.mocked(toast.success).mockReset();
    vi.mocked(toast.error).mockReset();
    permissions.clear();
    permissions.add("BOOKING_UPDATE");
  });

  afterEach(() => {
    vi.useRealTimers();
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
    mockedAccept.mockResolvedValue(buildBooking({ status: "ACCEPTED" }));
    const onDone = vi.fn();
    renderActions("PENDING", onDone);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() => expect(mockedAccept).toHaveBeenCalledWith("booking-1", null));
    await waitFor(() => expect(toast.success).toHaveBeenCalledWith("Booking accepted."));
    await waitFor(() => expect(onDone).toHaveBeenCalled());
  });

  it("accepts with the tables that were chosen", async () => {
    mockedAccept.mockResolvedValue(buildBooking({ status: "ACCEPTED" }));
    renderActions("PENDING", () => {}, ["t-1", "t-2"]);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() => expect(mockedAccept).toHaveBeenCalledWith("booking-1", ["t-1", "t-2"]));
  });

  it("declines only after a reason is given", async () => {
    mockedRefuse.mockResolvedValue(buildBooking({ status: "DECLINED" }));
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Decline" }));
    expect(mockedRefuse).not.toHaveBeenCalled();
    expect(screen.getByRole("button", { name: "Decline booking" })).toBeDisabled();

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Complet ce soir" } });
    fireEvent.click(screen.getByRole("button", { name: "Decline booking" }));

    await waitFor(() => expect(mockedRefuse).toHaveBeenCalledWith("booking-1", "decline", "Complet ce soir"));
  });

  it("cancels an accepted booking with a reason", async () => {
    mockedRefuse.mockResolvedValue(buildBooking({ status: "CANCELLED" }));
    renderActions("ACCEPTED");

    fireEvent.click(screen.getByRole("button", { name: "Cancel booking" }));
    fireEvent.change(screen.getByRole("textbox"), { target: { value: "Fermeture" } });
    fireEvent.click(screen.getByRole("button", { name: "Confirm cancellation" }));

    await waitFor(() => expect(mockedRefuse).toHaveBeenCalledWith("booking-1", "cancel", "Fermeture"));
  });

  it("explains a conflict instead of failing", async () => {
    mockedAccept.mockRejectedValue(new ApiError({ status: 409, detail: "stale" }));
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("This booking was just changed, refreshed."));
  });

  it("shows the reason the server gives when accepting would overbook the slot", async () => {
    mockedAccept.mockRejectedValue(
      new ApiError({ status: 422, detail: "accepting this booking would exceed the seats for that time slot" }),
    );
    renderActions("PENDING");

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() =>
      expect(toast.error).toHaveBeenCalledWith("accepting this booking would exceed the seats for that time slot"),
    );
  });
});
