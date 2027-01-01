import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { BookingsPage } from "./bookings-page";
import { buildBooking } from "./booking-fixtures";
import { clientFetch } from "@/lib/api/client";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>();
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const TABLES = [
  { id: "t-1", number: 1, seats: 4, area: "Terrace", free: true, proposed: true },
  { id: "t-2", number: 2, seats: 2, area: null, free: true, proposed: false },
  { id: "t-3", number: 3, seats: 8, area: null, free: false, proposed: false },
];

const FREE_TIMES = [
  { startsAt: "2026-10-10T19:00:00Z", available: true, remainingSeats: 8 },
  { startsAt: "2026-10-10T19:30:00Z", available: false, remainingSeats: 0 },
];

const accepted = buildBooking({
  status: "ACCEPTED",
  customer: { name: "Aminata Diallo", avatarUrl: null },
  tables: [TABLES[0]],
  attendanceActions: ["ARRIVED", "NO_SHOW"],
});

const mockedFetch = vi.mocked(clientFetch);
let changes: { path: string; method?: string; body?: unknown }[];
let answer: () => VendorBooking;

function serve(bookings: VendorBooking[], locations = [{ id: "loc-1", name: "ACI 2000" }]) {
  mockedFetch.mockImplementation(async (path, options = {}) => {
    if (options.method) {
      changes.push({ path, method: options.method, body: options.body });
      return answer();
    }
    if (path.endsWith("/counts")) return { REQUESTS: 0, UPCOMING: 1, HISTORY: 0 };
    if (path.endsWith("/tables") || path.startsWith("/api/bookings/free-tables")) return TABLES;
    if (path.startsWith("/api/bookings/free-times")) return FREE_TIMES;
    if (path === "/api/restaurant/locations") return locations;
    if (path.startsWith("/api/bookings/agenda")) {
      return { date: "2026-10-08", seats: 30, bookedDays: ["2026-10-10"], bookings: path.includes("date=2026-10-10") ? bookings : [] };
    }
    return { items: bookings, page: 0, size: 20, total: bookings.length };
  });
}

function renderPage() {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  render(
    <QueryClientProvider client={queryClient}>
      <BookingsPage />
    </QueryClientProvider>,
  );
}

async function openAgendaOfTheBooking() {
  renderPage();
  fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
  fireEvent.click(await screen.findByRole("option", { name: /Day agenda/ }));
  expect(await screen.findByText("No bookings that day")).toBeInTheDocument();
  expect(screen.getByLabelText("Day")).toHaveValue("2026-10-08");
  fireEvent.click(screen.getByRole("button", { name: /10 Oct/ }));
  return screen.findByText("Aminata Diallo");
}

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

describe("the bookings of a day", () => {
  beforeEach(() => {
    vi.useFakeTimers({ now: new Date("2026-10-10T18:30:00Z"), toFake: ["Date"] });
    changes = [];
    answer = () => accepted;
    permissions.clear();
    permissions.add("BOOKING_UPDATE");
    vi.mocked(toast.error).mockReset();
    mockedFetch.mockReset();
    serve([accepted]);
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it("shows who comes, at which table, and how many people", async () => {
    await openAgendaOfTheBooking();

    const day = screen.getByRole("region", { name: "Bookings of the day" });
    expect(day).toHaveTextContent("1 booking, 4 guests over the day, 30 seats");
    expect(within(day).getByText("Table 1")).toBeInTheDocument();
    expect(within(day).getByText("Expected")).toBeInTheDocument();
  });

  it("records the arrival and then offers to free the table", async () => {
    fireEvent.click(await openAgendaOfTheBooking());
    answer = () => ({ ...accepted, attendance: "ARRIVED", attendanceActions: ["LEFT", "CLEAR"] });
    fireEvent.click(await screen.findByRole("button", { name: "Customer arrived" }));

    expect(await screen.findByRole("button", { name: "Free the table" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Cancel booking" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Correct" }));
    await waitFor(() =>
      expect(changes).toEqual([
        { path: "/api/bookings/booking-1/arrived", method: "POST", body: undefined },
        { path: "/api/bookings/booking-1/attendance", method: "DELETE", body: undefined },
      ]),
    );
  });

  it("moves an accepted booking to another table, but never to one that is too small or taken", async () => {
    fireEvent.click(await openAgendaOfTheBooking());
    fireEvent.click(await screen.findByRole("button", { name: "Change" }));
    expect(screen.getByRole("checkbox", { name: /Table 3/ })).toBeDisabled();
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 1/ }));
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 2/ }));
    expect(screen.getByRole("button", { name: "Use these tables" })).toBeDisabled();
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 1/ }));
    fireEvent.click(screen.getByRole("button", { name: "Use these tables" }));

    await waitFor(() =>
      expect(changes).toEqual([
        { path: "/api/bookings/booking-1/tables", method: "PUT", body: { tableIds: ["t-1", "t-2"] } },
      ]),
    );
  });

  it("tells the customer about the change, with a few words", async () => {
    fireEvent.click(await openAgendaOfTheBooking());
    fireEvent.click(await screen.findByRole("button", { name: "Change" }));
    expect(screen.getByText("The customer will be told about the change.")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Message to the customer"), { target: { value: " Quieter there " } });
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 2/ }));
    fireEvent.click(screen.getByRole("button", { name: "Use these tables" }));

    await waitFor(() =>
      expect(changes[0]?.body).toEqual({ tableIds: ["t-1", "t-2"], message: "Quieter there" }),
    );
  });

  it("does not promise to tell a customer the restaurant added itself", async () => {
    serve([{ ...accepted, addedByRestaurant: true }]);
    fireEvent.click(await openAgendaOfTheBooking());
    fireEvent.click(await screen.findByRole("button", { name: "Change" }));

    expect(screen.queryByText("The customer will be told about the change.")).not.toBeInTheDocument();
  });

  it("shows why the server refused", async () => {
    fireEvent.click(await openAgendaOfTheBooking());
    answer = () => {
      throw new ApiError({ status: 422, detail: "it is too early" });
    };
    fireEvent.click(await screen.findByRole("button", { name: "Customer arrived" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("it is too early"));
  });

  it("changes nothing for someone who may only read", async () => {
    permissions.clear();
    fireEvent.click(await openAgendaOfTheBooking());

    expect(await screen.findByRole("region", { name: "Tables" })).toHaveTextContent("Table 1");
    expect(screen.queryByRole("button", { name: "Customer arrived" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Change" })).not.toBeInTheDocument();
    expect(mockedFetch).not.toHaveBeenCalledWith("/api/bookings/booking-1/tables");
  });

  it("accepts a request with the tables that were chosen", async () => {
    serve([buildBooking({ partySize: 2 })]);
    renderPage();
    fireEvent.click(await screen.findByText("+22370000001"));
    const tables = await screen.findByRole("region", { name: "Tables" });
    expect(tables).toHaveTextContent("Table 1");
    fireEvent.click(within(tables).getByRole("button", { name: "Change" }));
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 1/ }));
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 2/ }));
    fireEvent.click(screen.getByRole("button", { name: "Use these tables" }));
    expect(changes).toEqual([]);
    fireEvent.click(screen.getByRole("button", { name: "Accept" }));

    await waitFor(() =>
      expect(changes).toEqual([{ path: "/api/bookings/booking-1/accept", method: "POST", body: { tableIds: ["t-2"] } }]),
    );
  });

  async function fillAddForm() {
    await openAgendaOfTheBooking();
    fireEvent.click(screen.getByRole("button", { name: "Add a booking" }));
    fireEvent.change(await screen.findByLabelText("Customer name"), { target: { value: " Moussa Keita " } });
    fireEvent.change(screen.getByLabelText("Customer phone"), { target: { value: "70000042" } });
    expect(screen.getByLabelText("Booking day")).toHaveValue("2026-10-10");
    expect(await screen.findByRole("button", { name: "19:30" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Add booking" })).toBeDisabled();
    fireEvent.click(screen.getByRole("button", { name: "19:00" }));
  }

  it("adds a customer who calls, and sends the same request again after a refusal", async () => {
    await fillAddForm();
    expect(await screen.findByRole("region", { name: "Tables" })).toHaveTextContent("Table 1");
    answer = () => {
      throw new ApiError({ status: 409, detail: "the table was just taken" });
    };
    fireEvent.click(screen.getByRole("button", { name: "Add booking" }));
    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("the table was just taken"));
    answer = () => accepted;
    fireEvent.click(screen.getByRole("button", { name: "Add booking" }));
    await waitFor(() => expect(screen.queryByLabelText("Customer name")).not.toBeInTheDocument());

    expect(changes).toHaveLength(2);
    expect(changes[1]).toEqual(changes[0]);
    expect(changes[0]).toEqual({
      path: "/api/bookings",
      method: "POST",
      body: {
        requestId: expect.stringMatching(/^[0-9a-f-]{36}$/),
        locationId: "loc-1",
        date: "2026-10-10",
        time: "19:00",
        partySize: 2,
        name: "Moussa Keita",
        contactPhone: "+22370000042",
        tableIds: undefined,
      },
    });
  });

  it("adds a booking at the tables that were chosen", async () => {
    await fillAddForm();
    fireEvent.click(await screen.findByRole("button", { name: "Change" }));
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 1/ }));
    fireEvent.click(screen.getByRole("checkbox", { name: /Table 2/ }));
    fireEvent.click(screen.getByRole("button", { name: "Use these tables" }));
    fireEvent.click(screen.getByRole("button", { name: "Add booking" }));

    await waitFor(() => expect(changes[0]?.body).toMatchObject({ tableIds: ["t-2"] }));
  });

  it("does not offer to add a booking to someone who may only read", async () => {
    permissions.clear();
    await openAgendaOfTheBooking();

    expect(screen.queryByRole("button", { name: "Add a booking" })).not.toBeInTheDocument();
  });

  it("says that a customer added by the restaurant must be called when cancelling", async () => {
    serve([{ ...accepted, addedByRestaurant: true }]);
    fireEvent.click(await openAgendaOfTheBooking());
    fireEvent.click(await screen.findByRole("button", { name: "Cancel booking" }));

    expect(await screen.findByText("Naddina does not tell this customer. Call them.")).toBeInTheDocument();
    expect(screen.queryByText("This reason will be shown to the customer.")).not.toBeInTheDocument();
  });

  it("says that nobody answered instead of showing a refusal", async () => {
    serve([buildBooking({ status: "DECLINED", unanswered: true })]);
    renderPage();

    expect(await screen.findByText("Not answered")).toBeInTheDocument();
    expect(screen.queryByText("Declined")).not.toBeInTheDocument();
  });
});
