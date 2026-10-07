import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { customersReport, salesReport } from "@/lib/analytics/fixtures";
import * as analytics from "@/lib/analytics/queries";
import * as orders from "@/lib/orders/queries";
import type { OrderCounts } from "@/lib/orders/order-counts";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { VendorDashboard } from "./vendor-dashboard";

vi.mock("@/lib/analytics/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/analytics/queries")>("@/lib/analytics/queries");
  return { ...actual, fetchSales: vi.fn(), fetchCustomers: vi.fn() };
});
vi.mock("@/lib/orders/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/orders/queries")>("@/lib/orders/queries");
  return { ...actual, fetchOrders: vi.fn(), fetchOrderCounts: vi.fn(), fetchOrder: vi.fn() };
});

const granted = new Set<string>(["FINANCE_READ", "ORDER_READ"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({
    profile: { businessDisplayName: "Chez Awa" },
    can: (permission: string) => granted.has(permission),
  }),
}));
vi.mock("@/components/orders/order-detail-sheet", () => ({
  OrderDetailSheet: ({ orderId }: { orderId: string | null }) => (orderId ? <div>Order sheet for {orderId}</div> : null),
}));

const fetchSales = vi.mocked(analytics.fetchSales);
const fetchCustomers = vi.mocked(analytics.fetchCustomers);
const fetchOrders = vi.mocked(orders.fetchOrders);
const fetchOrderCounts = vi.mocked(orders.fetchOrderCounts);

function counts(overrides: Partial<OrderCounts> = {}): OrderCounts {
  return { PLACED: 2, ACCEPTED: 1, PREPARING: 1, READY_FOR_PICKUP: 3, DELIVERED: 0, REJECTED: 0, CANCELLED: 0, ...overrides };
}

function placedOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "AMS-ONE",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Awa Hamdallaye" },
    customer: null,
    delivery: {
      label: null,
      recipientName: "Awa",
      recipientPhone: null,
      landmark: "blue gate",
      street: null,
      neighborhood: null,
      city: null,
      buildingDetails: null,
      note: null,
    },
    lines: [
      {
        productName: "Riz gras",
        imageUrl: null,
        options: [],
        quantity: 2,
        unitPrice: { amountMinorUnits: 2500, currency: "XOF" },
        lineTotal: { amountMinorUnits: 5000, currency: "XOF" },
      },
    ],
    subtotal: { amountMinorUnits: 5000, currency: "XOF" },
    placedAt: "2026-09-26T12:00:00Z",
    paidAt: "2026-09-26T12:00:00Z",
    acceptedAt: null,
    preparingAt: null,
    readyAt: null,
    deliveredAt: null,
    rejectedAt: null,
    cancelledAt: null,
    respondBy: new Date(Date.now() + 10 * 60_000).toISOString(),
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function renderDashboard() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={client}>
      <VendorDashboard />
    </QueryClientProvider>,
  );
}

function text(value: string) {
  return (_: string, element: Element | null) => (element?.textContent ?? "").replace(/\s+/g, " ").trim() === value;
}

beforeEach(() => {
  vi.resetAllMocks();
  granted.clear();
  granted.add("FINANCE_READ");
  granted.add("ORDER_READ");
  fetchSales.mockResolvedValue(salesReport());
  fetchCustomers.mockResolvedValue(customersReport());
  fetchOrderCounts.mockResolvedValue(counts());
  fetchOrders.mockResolvedValue({ items: [placedOrder()], page: 0, size: 5, total: 1 });
});

vi.mock("@/components/subscription/subscription-notice", () => ({ SubscriptionNotice: () => null }));

describe("VendorDashboard", () => {
  it("leads with how many orders wait for an answer and a button to answer them", async () => {
    renderDashboard();

    expect(await screen.findByText("2 new orders are waiting for you")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Answer orders/ })).toHaveAttribute("href", "/orders/active");
    expect(screen.getByText("In the kitchen")).toBeInTheDocument();
    expect(screen.getByText("Ready")).toBeInTheDocument();
  });

  it("says the restaurant is caught up when nothing waits", async () => {
    fetchOrderCounts.mockResolvedValue(counts({ PLACED: 0 }));
    renderDashboard();

    expect(await screen.findByText("You are all caught up")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /See active orders/ })).toBeInTheDocument();
  });

  it("uses the singular for one waiting order", async () => {
    fetchOrderCounts.mockResolvedValue(counts({ PLACED: 1 }));
    renderDashboard();

    expect(await screen.findByText("1 new order is waiting for you")).toBeInTheDocument();
  });

  it("shows today's sales against yesterday's", async () => {
    renderDashboard();

    expect(await screen.findByText("Sales today")).toBeInTheDocument();
    expect(screen.getAllByText(text("7 000 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText(/2 orders today · 3 000 FCFA yesterday/)).toBeInTheDocument();
  });

  it("shows the weekly figures, the best sellers and the rush hours", async () => {
    renderDashboard();

    expect(await screen.findByText("Food sales, 7 days")).toBeInTheDocument();
    expect(screen.getByText("Orders, 7 days")).toBeInTheDocument();
    expect(screen.getByText("New customers, 7 days")).toBeInTheDocument();
    expect(screen.getByText("Best sellers this week")).toBeInTheDocument();
    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("Your busiest hour was Friday 19:00: 3 orders.")).toBeInTheDocument();
  });

  it("lists the orders to answer and opens one", async () => {
    renderDashboard();

    const row = await screen.findByRole("button", { name: /AMS-ONE/ });
    fireEvent.click(row);

    expect(screen.getByText("Order sheet for order-1")).toBeInTheDocument();
  });

  it("says nothing is waiting when there are no orders to answer", async () => {
    fetchOrders.mockResolvedValue({ items: [], page: 0, size: 5, total: 0 });
    renderDashboard();

    expect(await screen.findByText("Nothing is waiting")).toBeInTheDocument();
  });

  it("shows only the order parts to staff who cannot read finance", async () => {
    granted.delete("FINANCE_READ");
    renderDashboard();

    expect(await screen.findByText("2 new orders are waiting for you")).toBeInTheDocument();
    expect(screen.queryByText("Sales today")).not.toBeInTheDocument();
    expect(screen.queryByText("Best sellers this week")).not.toBeInTheDocument();
    await waitFor(() => expect(fetchOrders).toHaveBeenCalled());
    expect(fetchSales).not.toHaveBeenCalled();
    expect(fetchCustomers).not.toHaveBeenCalled();
  });

  it("greets staff who cannot read orders without any order figure", async () => {
    granted.delete("ORDER_READ");
    renderDashboard();

    expect(await screen.findByText(/Good (morning|afternoon|evening), Chez Awa/)).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /orders/i })).not.toBeInTheDocument();
    expect(fetchOrderCounts).not.toHaveBeenCalled();
  });
});
