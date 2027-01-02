import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { BookingsPage } from "./bookings-page";
import { buildBooking } from "./booking-fixtures";
import { fetchBookingCounts, fetchBookings, fetchTableChoices } from "@/lib/bookings/queries";
import type { BookingCounts } from "@/lib/bookings/booking-counts";
import type { BookingPage } from "@/lib/bookings/booking-page";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/bookings/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/bookings/queries")>("@/lib/bookings/queries");
  return { ...actual, fetchBookings: vi.fn(), fetchBookingCounts: vi.fn(), fetchTableChoices: vi.fn() };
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

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

describe("BookingsPage", () => {
  beforeEach(() => {
    vi.useFakeTimers({ now: new Date("2026-10-08T12:00:00Z"), toFake: ["Date"] });
    vi.mocked(fetchTableChoices).mockResolvedValue([]);
    mockedFetchBookings.mockReset();
    mockedFetchCounts.mockReset();
    mockedFetchCounts.mockResolvedValue(COUNTS);
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking()));
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it("opens on the requests with a count on every choice", async () => {
    renderPage();

    await waitFor(() => expect(screen.getByText("19:00")).toBeInTheDocument());
    expect(screen.getByText("Sat")).toBeInTheDocument();
    expect(screen.getByText("10")).toBeInTheDocument();
    expect(mockedFetchBookings).toHaveBeenCalledWith({ view: "REQUESTS", page: 0, size: 20 });
    fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
    expect(await screen.findByRole("option", { name: /Requests/ })).toHaveTextContent("2");
    expect(screen.getByRole("option", { name: /Upcoming/ })).toHaveTextContent("1");
    expect(screen.getByRole("option", { name: /History/ })).toHaveTextContent("5");
  });

  it("lists the guest, occasion, contact and status of a booking", async () => {
    renderPage();

    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());
    expect(screen.getByText("Birthday · ACI 2000")).toBeInTheDocument();
    expect(screen.getByText("Awaiting answer")).toBeInTheDocument();
  });

  it("asks the backend for the view that is chosen and starts from the first page", async () => {
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
    fireEvent.click(await screen.findByRole("option", { name: /Upcoming/ }));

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
              productId: "p-1",
              productName: "Poulet braisé",
              imageUrl: "https://img.test/poulet.png",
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
    expect(document.querySelectorAll('img[src="https://img.test/poulet.png"]').length).toBeGreaterThanOrEqual(2);
    expect(screen.getByRole("button", { name: "Accept" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Decline" })).toBeInTheDocument();
  });

  it("lists the extras the customer asked for with their price", async () => {
    const price = { amountMinorUnits: 15000, currency: "XOF" };
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking({ extras: [{ id: "extra-1", name: "Gâteau", price }] })));
    renderPage();
    fireEvent.click(await screen.findByText("+22370000001"));

    expect(screen.getByText("Extras")).toBeInTheDocument();
    expect(screen.getByText("Gâteau")).toBeInTheDocument();
    expect(screen.getByText(/^15.000/)).toBeInTheDocument();
  });

  it("shows the reason on a declined booking", async () => {
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking({ status: "DECLINED", reason: "Complet" })));
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    fireEvent.click(screen.getByText("+22370000001"));

    await waitFor(() => expect(screen.getByText("Complet")).toBeInTheDocument());
    expect(screen.queryByRole("button", { name: "Accept" })).not.toBeInTheDocument();
  });

  it("shows the dish pictures in the list and a placeholder for a dish without a picture", async () => {
    const dish = (name: string, imageUrl: string | null) => ({
      productId: name,
      productName: name,
      imageUrl,
      options: [],
      quantity: 1,
      unitPrice: { amountMinorUnits: 1000, currency: "XOF" },
      lineTotal: { amountMinorUnits: 1000, currency: "XOF" },
    });
    mockedFetchBookings.mockResolvedValue(
      pageOf(
        buildBooking({
          items: [dish("A", "https://img.test/a.png"), dish("B", null), dish("C", "https://img.test/c.png"), dish("D", "https://img.test/d.png")],
        }),
      ),
    );
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    expect(document.querySelector('img[src="https://img.test/a.png"]')).not.toBeNull();
    expect(document.querySelector('img[src="https://img.test/c.png"]')).not.toBeNull();
    expect(document.querySelector('img[src="https://img.test/d.png"]')).toBeNull();
    expect(screen.getByText("+1")).toBeInTheDocument();
  });

  it("shows a dash in the dishes column when nothing was chosen in advance", async () => {
    mockedFetchBookings.mockResolvedValue(pageOf(buildBooking()));
    renderPage();
    await waitFor(() => expect(screen.getByText("+22370000001")).toBeInTheDocument());

    expect(screen.getByText("—")).toBeInTheDocument();
  });
});
