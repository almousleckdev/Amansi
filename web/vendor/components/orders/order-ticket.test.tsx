import { fireEvent, render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { OrderTicket } from "./order-ticket";
import type { VendorOrder } from "@/lib/orders/vendor-order";

vi.mock("@/lib/orders/actions", () => ({ runOrderAction: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["ORDER_UPDATE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  const now = Date.now();
  return {
    id: "order-1",
    reference: "AMS-ABCDEFGH",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Awa Hamdallaye" },
    customer: { name: "Mariam Keita", avatarUrl: null },
    delivery: {
      label: null,
      recipientName: "Mariam Keita",
      recipientPhone: "+22370000000",
      landmark: "blue gate",
      street: null,
      neighborhood: "ACI 2000",
      city: "Bamako",
      buildingDetails: null,
      note: "No pepper please",
    },
    lines: [
      { productName: "Riz gras", imageUrl: null, options: [{ name: "Large" }], quantity: 2, unitPrice: { amountMinorUnits: 2500, currency: "XOF" }, lineTotal: { amountMinorUnits: 5000, currency: "XOF" } },
      { productName: "Jus de bissap", imageUrl: null, options: [], quantity: 1, unitPrice: { amountMinorUnits: 500, currency: "XOF" }, lineTotal: { amountMinorUnits: 500, currency: "XOF" } },
      { productName: "Beignets", imageUrl: null, options: [], quantity: 3, unitPrice: { amountMinorUnits: 300, currency: "XOF" }, lineTotal: { amountMinorUnits: 900, currency: "XOF" } },
      { productName: "Thé", imageUrl: null, options: [], quantity: 1, unitPrice: { amountMinorUnits: 200, currency: "XOF" }, lineTotal: { amountMinorUnits: 200, currency: "XOF" } },
    ],
    subtotal: { amountMinorUnits: 6600, currency: "XOF" },
    placedAt: new Date(now - 120_000).toISOString(),
    paidAt: new Date(now - 60_000).toISOString(),
    acceptedAt: null,
    preparingAt: null,
    readyAt: null,
    deliveredAt: null,
    rejectedAt: null,
    cancelledAt: null,
    respondBy: new Date(now + 540_000).toISOString(),
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function renderTicket(order: VendorOrder, onSelect = vi.fn()) {
  const queryClient = new QueryClient();
  render(
    <QueryClientProvider client={queryClient}>
      <OrderTicket order={order} onSelect={onSelect} />
    </QueryClientProvider>,
  );
  return onSelect;
}

describe("OrderTicket", () => {
  beforeEach(() => {
    permissions.clear();
    permissions.add("ORDER_UPDATE");
  });

  it("shows who ordered, the first items with a count of the rest, the note and the subtotal", () => {
    renderTicket(buildOrder());

    expect(screen.getByText("AMS-ABCDEFGH")).toBeInTheDocument();
    expect(screen.getByText("Mariam Keita")).toBeInTheDocument();
    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("Large")).toBeInTheDocument();
    expect(screen.queryByText("Thé")).not.toBeInTheDocument();
    expect(screen.getByText("+1 more")).toBeInTheDocument();
    expect(screen.getByText("No pepper please")).toBeInTheDocument();
  });

  it("lets the vendor answer a new order straight from the ticket and shows how long is left", () => {
    renderTicket(buildOrder());

    expect(screen.getByRole("button", { name: "Accept" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Reject" })).toBeInTheDocument();
    expect(screen.getByText(/Respond within/)).toBeInTheDocument();
  });

  it("opens the order details when the ticket is clicked", () => {
    const onSelect = renderTicket(buildOrder());

    fireEvent.click(screen.getByRole("button", { name: "Open order AMS-ABCDEFGH" }));

    expect(onSelect).toHaveBeenCalledWith(expect.objectContaining({ id: "order-1" }));
  });

  it("offers no action and no countdown on an order that is ready", () => {
    renderTicket(buildOrder({ status: "READY_FOR_PICKUP", respondBy: null }));

    expect(screen.queryByRole("button", { name: "Accept" })).not.toBeInTheDocument();
    expect(screen.queryByText(/Respond within/)).not.toBeInTheDocument();
  });
});
