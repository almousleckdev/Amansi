import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { PayoutDetailSheet } from "./payout-detail-sheet";
import * as queries from "@/lib/analytics/queries";
import type { BusinessPayout } from "@/lib/analytics/business-payout";
import type { PayoutOrdersPage } from "@/lib/analytics/payout-orders-page";

vi.mock("@/lib/analytics/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/analytics/queries")>("@/lib/analytics/queries");
  return { ...actual, fetchPayoutDetail: vi.fn(), fetchPayoutOrders: vi.fn() };
});

const fetchDetail = vi.mocked(queries.fetchPayoutDetail);
const fetchOrders = vi.mocked(queries.fetchPayoutOrders);

function detail(overrides: Partial<BusinessPayout> = {}): BusinessPayout {
  return {
    currency: "XOF",
    balance: { id: "b1", name: "Chez Awa", orders: 5, grossFoodSales: 21000, refundedFoodSales: 4000, awaitingPayout: 17000, lastSaleAt: "2026-09-26T10:00:00Z" },
    locations: [
      { id: "l1", name: "Hamdallaye", orders: 3, grossFoodSales: 12000, refundedFoodSales: 0, awaitingPayout: 12000 },
      { id: "l2", name: "ACI 2000", orders: 2, grossFoodSales: 9000, refundedFoodSales: 4000, awaitingPayout: 5000 },
    ],
    ...overrides,
  };
}

const ORDERS: PayoutOrdersPage = {
  currency: "XOF",
  page: 0,
  size: 10,
  total: 2,
  items: [
    { id: "o1", reference: "AMS-KEPT0001", locationName: "Hamdallaye", status: "DELIVERED", foodSales: 5000, refunded: false, paidAt: "2026-09-26T10:00:00Z" },
    { id: "o2", reference: "AMS-REFUND01", locationName: "ACI 2000", status: "CANCELLED", foodSales: 4000, refunded: true, paidAt: "2026-09-25T10:00:00Z" },
  ],
};

function renderSheet(businessId: string | null, onClose = vi.fn()) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <PayoutDetailSheet businessId={businessId} onClose={onClose} />
    </QueryClientProvider>,
  );
  return onClose;
}

describe("PayoutDetailSheet", () => {
  beforeEach(() => {
    fetchDetail.mockReset();
    fetchOrders.mockReset();
    fetchDetail.mockResolvedValue(detail());
    fetchOrders.mockResolvedValue(ORDERS);
  });

  it("renders nothing while no restaurant is selected", () => {
    renderSheet(null);

    expect(fetchDetail).not.toHaveBeenCalled();
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });

  it("shows the restaurant's balance, the split by location and the orders behind it", async () => {
    renderSheet("b1");

    expect(await screen.findByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByText("17 000 FCFA")).toBeInTheDocument();
    expect(screen.getByText("Hamdallaye", { selector: "td" })).toBeInTheDocument();
    expect(await screen.findByText("AMS-KEPT0001")).toBeInTheDocument();
    expect(screen.getByText("Owed")).toBeInTheDocument();
    expect(screen.getByText("Refunded", { selector: "span" })).toBeInTheDocument();
    expect(fetchDetail).toHaveBeenCalledWith("b1");
  });

  it("skips the location split for a restaurant with a single location", async () => {
    fetchDetail.mockResolvedValue(detail({ locations: [{ id: "l1", name: "Hamdallaye", orders: 5, grossFoodSales: 21000, refundedFoodSales: 4000, awaitingPayout: 17000 }] }));
    renderSheet("b1");

    await screen.findByText("Chez Awa");

    expect(screen.queryByText("By location")).not.toBeInTheDocument();
  });

  it("reports a failure with a way to retry", async () => {
    fetchDetail.mockRejectedValueOnce(new Error("boom"));
    renderSheet("b1");

    const retry = await screen.findByRole("button", { name: /Try again|Retry/i });
    fireEvent.click(retry);

    await waitFor(() => expect(fetchDetail).toHaveBeenCalledTimes(2));
  });
});
