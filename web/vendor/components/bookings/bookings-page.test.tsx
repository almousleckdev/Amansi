import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { BookingsPage } from "./bookings-page";
import { buildBooking } from "./booking-fixtures";
import { fetchBookingCounts, fetchBookings } from "@/lib/bookings/queries";
import type { BookingCounts, BookingPage } from "@/lib/bookings/types";
import { ApiError } from "@/types/api";

vi.mock("@/lib/bookings/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/bookings/queries")>("@/lib/bookings/queries");
  return { ...actual, fetchBookings: vi.fn(), fetchBookingCounts: vi.fn() };
});
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: () => true }),
}));

const mockedFetchBookings = vi.mocked(fetchBookings);
const mockedFetchCounts = vi.mocked(fetchBookingCounts);

const COUNTS: BookingCounts = { REQUESTS: 2, UPCOMING: 1, HISTORY: 5 };

function pageOf(...bookings: ReturnType<typeof buildBooking>[]): BookingPage {
  return { items: bookings, page: 0, size: 20, total: bookings.length };
}

function renderPage() {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <BookingsPage />
    </QueryClientProvider>,
  );
}

describe("BookingsPage", () => {
  beforeEach(() => {
    mockedFetchBookings.mockReset();
    mockedFetchCounts.mockReset();
    mockedFetchCounts.mockResolvedValue(COUNTS);
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking()));
  });

  it("opens on the requests with a count on every tab", async () => {
    renderPage();

    await waitFor(() => expect(screen.getByText("Sat 10 Oct, 19:00")).toBeInTheDocument());
    expect(mockedFetchBookings).toHaveBeenCalledWith({ view: "REQUESTS", page: 0, size: 20 });
    expect(screen.getByRole("button", { name: /Requests/ })).toHaveTextContent("2");
    expect(screen.getByRole("button", { name: /Upcoming/ })).toHaveTextContent("1");
    expect(screen.getByRole("button", { name: /History/ })).toHaveTextContent("5");
  });

  it("lists the guest, occasion, contact and status of a booking", async () => {
    renderPage();

    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());
    expect(screen.getByText("ACI 2000")).toBeInTheDocument();
    expect(screen.getByText("Birthday")).toBeInTheDocument();
    expect(screen.getByText("Awaiting answer")).toBeInTheDocument();
  });

  it("asks the backend for the view that is chosen and starts from the first page", async () => {
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    fireEvent.click(screen.getByRole("button", { name: /Upcoming/ }));

    await waitFor(() => expect(mockedFetchBookings).toHaveBeenCalledWith({ view: "UPCOMING", page: 0, size: 20 }));
  });

  it("says so when a view is empty", async () => {
    mockedFetchBookings.mockResolvedValue(pageOf());
    renderPage();

    await waitFor(() => expect(screen.getByText("No requests")).toBeInTheDocument());
    expect(screen.getByText("New table requests will appear here.")).toBeInTheDocument();
  });

  it("offers a retry when the list cannot load", async () => {
    mockedFetchBookings.mockRejectedValue(new ApiError({ status: 500, detail: "Boom" }));
    renderPage();

    await waitFor(() => expect(screen.getByText("Boom")).toBeInTheDocument());

    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking()));
    fireEvent.click(screen.getByRole("button", { name: /Try again|Retry/i }));

    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());
  });

  it("opens the details with the note, the dishes chosen in advance and the actions", async () => {
    mockedFetchBookings.mockResolvedValue(
      pageOf(
        buildBooking({
          items: [
            {
              productName: "Poulet braisé",
              options: [{ id: "o-1", name: "Large" }],
              quantity: 2,
              unitPrice: { amountMinorUnits: 4500, currency: "XOF" },
              lineTotal: { amountMinorUnits: 9000, currency: "XOF" },
            },
          ],
          estimatedTotal: { amountMinorUnits: 9000, currency: "XOF" },
        }),
      ),
    );
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    fireEvent.click(screen.getByText("+22370000001"));

    await waitFor(() => expect(screen.getByText("Un gâteau svp")).toBeInTheDocument());
    expect(screen.getByText("Poulet braisé")).toBeInTheDocument();
    expect(screen.getByText("Large")).toBeInTheDocument();
    expect(screen.getByText("Nothing is paid in advance.", { selector: "p" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Accept" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Decline" })).toBeInTheDocument();
  });

  it("shows the reason on a declined booking", async () => {
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking({ status: "DECLINED", reason: "Complet" })));
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    fireEvent.click(screen.getByText("+22370000001"));

    await waitFor(() => expect(screen.getByText("Complet")).toBeInTheDocument());
    expect(screen.queryByRole("button", { name: "Accept" })).not.toBeInTheDocument();
  });
});
