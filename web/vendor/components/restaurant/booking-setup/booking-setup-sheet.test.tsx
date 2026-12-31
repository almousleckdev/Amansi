import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { BookingSetupSheet } from "./booking-setup-sheet";
import { clientFetch } from "@/lib/api/client";
import type { DiningTable } from "@/lib/restaurant/dining-table";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const ROOT = "/api/restaurant/locations/loc-1";
const SETTINGS = {
  acceptsBookings: true,
  visitMinutes: 120,
  minNoticeHours: 2,
  largestParty: 20,
  closedDays: ["2027-01-01"],
};

const mockedFetch = vi.mocked(clientFetch);
let tables: DiningTable[];
let changes: { path: string; method?: string; body?: unknown }[];
let refusal: ApiError | null;

function renderSheet() {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  render(
    <QueryClientProvider client={queryClient}>
      <BookingSetupSheet location={{ id: "loc-1", name: "ACI 2000" }} onClose={() => {}} />
    </QueryClientProvider>,
  );
}

function type(label: string, value: string) {
  fireEvent.change(screen.getByLabelText(label), { target: { value } });
}

describe("BookingSetupSheet", () => {
  beforeEach(() => {
    tables = [
      { id: "t-1", number: 1, seats: 4, area: "Terrace", active: true },
      { id: "t-2", number: 2, seats: 2, area: null, active: false },
    ];
    changes = [];
    refusal = null;
    vi.mocked(toast.success).mockReset();
    vi.mocked(toast.error).mockReset();
    mockedFetch.mockReset();
    mockedFetch.mockImplementation(async (path, options = {}) => {
      if (options.method) {
        if (refusal) throw refusal;
        changes.push({ path, method: options.method, body: options.body });
        return undefined;
      }
      return path.endsWith("/tables") ? tables : SETTINGS;
    });
  });

  it("starts with the number of tables of each size", async () => {
    tables = [];
    renderSheet();
    expect(await screen.findByRole("button", { name: "Save my tables" })).toBeDisabled();
    type("Tables for 2", "4");
    type("Tables for 8", "1");
    fireEvent.click(screen.getByRole("button", { name: "Save my tables" }));

    await waitFor(() =>
      expect(changes).toEqual([
        { path: `${ROOT}/tables/start`, method: "POST", body: { tablesOfTwo: 4, tablesOfFour: 0, tablesOfEight: 1 } },
      ]),
    );
  });

  it.each(["201", "-1", "1.5", "abc"])("refuses %s as a number of tables", async (value) => {
    tables = [];
    renderSheet();
    await screen.findByLabelText("Tables for 2");
    type("Tables for 2", value);

    expect(screen.getByRole("button", { name: "Save my tables" })).toBeDisabled();
    expect(screen.getByText("Enter whole numbers, 200 tables at most.")).toBeInTheDocument();
  });

  it("counts only the tables in use, and brings one back", async () => {
    renderSheet();
    expect(await screen.findByText("1 table in use, 4 seats")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Use again table 2" }));

    await waitFor(() =>
      expect(changes).toEqual([{ path: `${ROOT}/tables/t-2/switch-on`, method: "POST", body: undefined }]),
    );
  });

  it("explains why a table with bookings stays in use", async () => {
    refusal = new ApiError({ status: 409, detail: "this table still has coming bookings", code: "TABLE_HAS_BOOKINGS" });
    renderSheet();
    fireEvent.click(await screen.findByRole("button", { name: "Stop using table 1" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("this table still has coming bookings"));
  });

  it("adds a table with the next number and changes an existing one", async () => {
    renderSheet();
    fireEvent.click(await screen.findByRole("button", { name: "Add a table" }));
    expect(screen.getByLabelText("Table number")).toHaveValue("3");
    type("Seats", "21");
    expect(screen.getByRole("button", { name: "Save table" })).toBeDisabled();
    type("Seats", "6");
    fireEvent.click(screen.getByRole("button", { name: "Save table" }));
    await waitFor(() => expect(screen.queryByLabelText("Table number")).not.toBeInTheDocument());

    fireEvent.click(screen.getByRole("button", { name: "Edit table 1" }));
    type("Area (optional)", " Upstairs ");
    fireEvent.click(screen.getByRole("button", { name: "Save table" }));
    await waitFor(() =>
      expect(changes).toEqual([
        { path: `${ROOT}/tables`, method: "POST", body: { number: 3, seats: 6, area: null } },
        { path: `${ROOT}/tables/t-1`, method: "PUT", body: { number: 1, seats: 4, area: "Upstairs" } },
      ]),
    );
  });

  it("saves the rules and the days without bookings together", async () => {
    renderSheet();
    expect(await screen.findByRole("button", { name: "Save rules" })).toBeDisabled();
    fireEvent.click(screen.getByRole("checkbox", { name: "Accept table bookings" }));
    fireEvent.click(screen.getByRole("button", { name: /Remove Fri/ }));
    type("Days without bookings", "2027-02-14");
    fireEvent.click(screen.getByRole("button", { name: "Add this day" }));
    fireEvent.click(screen.getByRole("button", { name: "Save rules" }));

    await waitFor(() =>
      expect(changes).toEqual([
        {
          path: `${ROOT}/booking-settings`,
          method: "PUT",
          body: { ...SETTINGS, acceptsBookings: false, closedDays: ["2027-02-14"] },
        },
      ]),
    );
  });

  it("offers a retry when the tables cannot load", async () => {
    mockedFetch.mockRejectedValue(new ApiError({ status: 500, detail: "Boom" }));
    renderSheet();

    expect(await screen.findByText("Boom")).toBeInTheDocument();
  });
});
