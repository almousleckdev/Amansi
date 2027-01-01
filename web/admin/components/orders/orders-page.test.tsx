import { fireEvent, render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { clientFetch } from "@/lib/api/client";
import type { AdminTableOrder } from "@/lib/orders/admin-table-order";
import { OrdersPage } from "./orders-page";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));

const fetchMock = vi.mocked(clientFetch);

const CASH_ORDER: AdminTableOrder = {
  businessId: "b-1",
  businessName: "Chez Fatou",
  locationName: "Badalabougou",
  tableNumber: 5,
  order: {
    id: "o-1",
    reference: "AMS-TABLE",
    status: "REJECTED",
    payment: "CASH",
    total: { amountMinorUnits: 5500, currency: "XOF" },
    lines: [],
    placedAt: "2027-01-01T20:00:00Z",
    paidAt: null,
    acceptedAt: null,
    preparingAt: null,
    servedAt: null,
    cancelReason: null,
    statusReason: "Kitchen closed",
  },
};

describe("Admin OrdersPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    fetchMock.mockImplementation(async (url) =>
      String(url).startsWith("/api/table-orders")
        ? { items: [CASH_ORDER], page: 0, size: 20, total: 1 }
        : { items: [], page: 0, size: 20, total: 0 },
    );
    render(
      <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
        <OrdersPage />
      </QueryClientProvider>,
    );
  });

  it("opens on the delivery orders", async () => {
    expect(await screen.findByText("No orders found")).toBeInTheDocument();
    expect(fetchMock.mock.calls.every(([url]) => String(url).startsWith("/api/orders"))).toBe(true);
  });

  it("shows the table, the means of payment and the reason of a table order", async () => {
    fireEvent.click(screen.getByRole("button", { name: "At the table" }));

    expect(await screen.findByText("Cash, not paid")).toBeInTheDocument();
    expect(screen.getByText("5")).toBeInTheDocument();
    fireEvent.click(screen.getByText("AMS-TABLE"));

    expect(await screen.findByText("Kitchen closed")).toBeInTheDocument();
  });
});
