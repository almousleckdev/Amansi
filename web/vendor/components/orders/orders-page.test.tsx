import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { OrdersPage } from "./orders-page";
import type { OrderCounts } from "@/lib/orders/order-counts";
import type { OrderPage } from "@/lib/orders/order-page";
import type { OrderStatus } from "@/lib/orders/order-status";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { fetchOrderCounts, fetchOrders } from "@/lib/orders/queries";

vi.mock("@/lib/orders/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/orders/queries")>("@/lib/orders/queries");
  return {
    ...actual,
    fetchOrders: vi.fn(),
    fetchOrderCounts: vi.fn(),
  };
});

vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: () => true }),
}));
vi.mock("@/lib/orders/actions", () => ({ runOrderAction: vi.fn() }));

const mockedFetchOrders = vi.mocked(fetchOrders);
const mockedFetchOrderCounts = vi.mocked(fetchOrderCounts);

beforeAll(() => {
  if (!Element.prototype.hasPointerCapture) {
    Element.prototype.hasPointerCapture = () => false;
  }
  if (!Element.prototype.setPointerCapture) {
    Element.prototype.setPointerCapture = () => {};
  }
  if (!Element.prototype.releasePointerCapture) {
    Element.prototype.releasePointerCapture = () => {};
  }
  if (!Element.prototype.scrollIntoView) {
    Element.prototype.scrollIntoView = () => {};
  }
});

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "ORD-1001",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Bamako Center" },
    customer: null,
    delivery: {
      label: null,
      recipientName: "Awa Traore",
      recipientPhone: "+22370000000",
      landmark: "blue gate near Total",
      street: null,
      neighborhood: null,
      city: null,
      buildingDetails: null,
      note: null,
    },
    lines: [
      {
        productName: "Jollof Rice",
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
    respondBy: "2026-09-26T12:15:00Z",
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function buildPage(items: VendorOrder[]): OrderPage {
  return { items, page: 0, size: 20, total: items.length };
}

const COUNTS: OrderCounts = {
  PLACED: 3,
  ACCEPTED: 2,
  PREPARING: 1,
  READY_FOR_PICKUP: 4,
  DELIVERED: 0,
  REJECTED: 0,
  CANCELLED: 0,
};

function renderWithClient(ui: React.ReactElement) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(<QueryClientProvider client={queryClient}>{ui}</QueryClientProvider>);
}

describe("OrdersPage (Active variant)", () => {
  const activeProps = {
    title: "Active Orders",
    statuses: ["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"] as OrderStatus[],
    defaultSort: "oldest" as const,
    tabs: [
      { label: "New", statuses: ["PLACED"] as OrderStatus[], sort: "oldest" as const },
      { label: "Preparing", statuses: ["ACCEPTED", "PREPARING"] as OrderStatus[], sort: "newest" as const },
      { label: "Ready", statuses: ["READY_FOR_PICKUP"] as OrderStatus[], sort: "newest" as const },
    ],
    description: "Orders for the test.",
    emptyTitle: "No active orders",
    emptyDescription: "Your new orders will appear here.",
  };

  beforeEach(() => {
    mockedFetchOrders.mockReset();
    mockedFetchOrderCounts.mockReset();
    mockedFetchOrderCounts.mockResolvedValue(COUNTS);
    mockedFetchOrders.mockResolvedValue(buildPage([buildOrder()]));
  });

  it("shows the stage choices with counts and defaults to New, oldest", async () => {
    renderWithClient(<OrdersPage {...activeProps} />);

    fireEvent.click(await screen.findByRole("combobox", { name: "Stage" }));
    expect(await screen.findByRole("option", { name: /New\s*3/ })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: /Preparing\s*3/ })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: /Ready\s*4/ })).toBeInTheDocument();

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({ statuses: ["PLACED"], sort: "oldest", page: 0, size: 20 }),
    );
  });

  it("refetches with the Preparing tab's statuses and sort when clicked", async () => {
    renderWithClient(<OrdersPage {...activeProps} />);
    await waitFor(() => expect(mockedFetchOrders).toHaveBeenCalled());

    fireEvent.click(await screen.findByRole("combobox", { name: "Stage" }));
    fireEvent.click(await screen.findByRole("option", { name: /Preparing\s*3/ }));

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({
        statuses: ["ACCEPTED", "PREPARING"],
        sort: "newest",
        page: 0,
        size: 20,
      }),
    );
  });

  it("shows the empty state when there are no orders", async () => {
    mockedFetchOrders.mockResolvedValue(buildPage([]));
    renderWithClient(<OrdersPage {...activeProps} />);

    expect(await screen.findByText("Your new orders will appear here.")).toBeInTheDocument();
  });

  it("moves back to the last real page instead of showing the empty state when a poll empties the current page", async () => {
    mockedFetchOrders.mockImplementation(async ({ page }) =>
      page === 0
        ? { items: [buildOrder()], page: 0, size: 20, total: 21 }
        : { items: [], page, size: 20, total: 20 },
    );
    renderWithClient(<OrdersPage {...activeProps} />);
    await screen.findByText("ORD-1001");

    fireEvent.click(screen.getByRole("button", { name: /Next/ }));

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({ statuses: ["PLACED"], sort: "oldest", page: 1, size: 20 }),
    );
    await waitFor(() =>
      expect(mockedFetchOrders.mock.calls.filter(([params]) => params.page === 0).length).toBeGreaterThanOrEqual(2),
    );
    expect(await screen.findByText("ORD-1001")).toBeInTheDocument();
    expect(screen.queryByText("No active orders")).not.toBeInTheDocument();
    expect(screen.getByText("Showing 1-20 of 21")).toBeInTheDocument();
  });

  it("shows the error state when fetchOrders rejects", async () => {
    mockedFetchOrders.mockRejectedValue(new Error("boom"));
    renderWithClient(<OrdersPage {...activeProps} />);

    expect(await screen.findByText(/Something went wrong/)).toBeInTheDocument();
  });

  it("refetches when the Refresh button is clicked", async () => {
    renderWithClient(<OrdersPage {...activeProps} />);
    await waitFor(() => expect(mockedFetchOrders).toHaveBeenCalledTimes(1));

    fireEvent.click(screen.getByRole("button", { name: /Refresh/ }));

    await waitFor(() => expect(mockedFetchOrders).toHaveBeenCalledTimes(2));
  });
});

describe("OrdersPage (History variant)", () => {
  beforeEach(() => {
    mockedFetchOrders.mockReset();
    mockedFetchOrderCounts.mockReset();
    mockedFetchOrderCounts.mockResolvedValue(COUNTS);
    mockedFetchOrders.mockResolvedValue(buildPage([buildOrder({ status: "REJECTED" })]));
  });

  it("queries the history statuses, newest first, with no tabs", async () => {
    renderWithClient(
      <OrdersPage
        title="Order History" description="Orders for the test."
        statuses={["REJECTED", "CANCELLED"]}
        defaultSort="newest"
        emptyTitle="No past orders"
        emptyDescription="Completed orders will appear here."
      />,
    );

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({
        statuses: ["REJECTED", "CANCELLED"],
        sort: "newest",
        page: 0,
        size: 20,
      }),
    );
    expect(screen.queryByRole("combobox", { name: "Stage" })).not.toBeInTheDocument();
  });
});

describe("OrdersPage (All variant)", () => {
  const allStatuses: OrderStatus[] = ["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP", "REJECTED", "CANCELLED"];

  beforeEach(() => {
    mockedFetchOrders.mockReset();
    mockedFetchOrderCounts.mockReset();
    mockedFetchOrderCounts.mockResolvedValue(COUNTS);
    mockedFetchOrders.mockResolvedValue(buildPage([buildOrder()]));
  });

  it("shows a status filter and queries with the chosen status", async () => {
    renderWithClient(
      <OrdersPage
        title="All Orders" description="Orders for the test."
        statuses={allStatuses}
        defaultSort="newest"
        showStatusFilter
        emptyTitle="No orders yet"
        emptyDescription="Orders will appear here once customers start ordering."
      />,
    );

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({ statuses: allStatuses, sort: "newest", page: 0, size: 20 }),
    );

    fireEvent.click(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByText("Accepted"));

    await waitFor(() =>
      expect(mockedFetchOrders).toHaveBeenCalledWith({ statuses: ["ACCEPTED"], sort: "newest", page: 0, size: 20 }),
    );
  });
});
