import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { OrderDetailSheet } from "./order-detail-sheet";
import { fetchOrder } from "@/lib/orders/queries";
import type { VendorOrder } from "@/lib/orders/vendor-order";

vi.mock("@/lib/orders/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/orders/queries")>("@/lib/orders/queries");
  return { ...actual, fetchOrder: vi.fn() };
});
vi.mock("@/lib/orders/actions", () => ({ runOrderAction: vi.fn() }));
vi.mock("@/components/orders/live-tracking-panel", () => ({
  LiveTrackingPanel: ({ orderId }: { orderId: string }) => <div data-testid="live-tracking-panel">{orderId}</div>,
}));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["ORDER_UPDATE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const mockedFetchOrder = vi.mocked(fetchOrder);

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "ORD-1001",
    status: "REJECTED",
    statusReason: "Out of stock",
    location: { id: "loc-1", name: "Bamako Center" },
    customer: null,
    delivery: {
      label: null,
      recipientName: "Awa Traore",
      recipientPhone: "+22370000000",
      landmark: "blue gate near Total",
      street: "Rue 1",
      neighborhood: "ACI 2000",
      city: "Bamako",
      buildingDetails: "Gate 1",
      note: null,
    },
    lines: [
      {
        productName: "Jollof Rice",
        imageUrl: null,
        options: [{ name: "Extra spicy" }],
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
    rejectedAt: "2026-09-26T12:05:00Z",
    cancelledAt: null,
    respondBy: null,
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function renderWithClient(ui: React.ReactElement) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(<QueryClientProvider client={queryClient}>{ui}</QueryClientProvider>);
}

describe("OrderDetailSheet", () => {
  beforeEach(() => {
    mockedFetchOrder.mockReset();
    permissions.clear();
    permissions.add("ORDER_UPDATE");
  });

  it("renders nothing when orderId is null", () => {
    const { container } = renderWithClient(<OrderDetailSheet orderId={null} onClose={() => {}} />);
    expect(container).toBeEmptyDOMElement();
  });

  it("shows a loading skeleton before the order loads", () => {
    mockedFetchOrder.mockReturnValue(new Promise(() => {}));
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);
    expect(document.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("shows an error state when the fetch rejects", async () => {
    mockedFetchOrder.mockRejectedValue(new Error("boom"));
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);
    expect(await screen.findByText(/Something went wrong/)).toBeInTheDocument();
  });

  it("shows who ordered with their name and photo, the receiver, a call link and a map link to the address", async () => {
    mockedFetchOrder.mockResolvedValue(
      buildOrder({
        customer: { name: "Mariam Keita", avatarUrl: "https://files.example/mariam.jpg" },
        delivery: { ...buildOrder().delivery, label: "Home" },
      }),
    );
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    expect(await screen.findByText("Mariam Keita")).toBeInTheDocument();
    expect(screen.getByText("Receiver: Awa Traore")).toBeInTheDocument();
    expect(screen.getByText("Home")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "+22370000000" })).toHaveAttribute("href", "tel:+22370000000");
    const mapLink = screen.getByRole("link", { name: "Open in Google Maps" });
    expect(mapLink.getAttribute("href")).toContain("query=Rue%201%2C%20ACI%202000");
    expect(mapLink.getAttribute("href")).not.toMatch(/\d+\.\d+,-?\d+\.\d+/);
  });

  it("falls back to the receiver's name and an initial when the customer has no account name or photo", async () => {
    mockedFetchOrder.mockResolvedValue(buildOrder({ customer: null }));
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    expect(await screen.findByText("Awa Traore")).toBeInTheDocument();
    expect(screen.queryByText(/Receiver:/)).not.toBeInTheDocument();
    expect(screen.getByText("A")).toBeInTheDocument();
  });

  it("shows the reference, items with options and quantity, the subtotal, the reason, and the customer's contact and delivery address", async () => {
    mockedFetchOrder.mockResolvedValue(buildOrder());
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    expect(await screen.findByText("ORD-1001")).toBeInTheDocument();
    expect(screen.getByText("Jollof Rice")).toBeInTheDocument();
    expect(screen.getByText("Extra spicy")).toBeInTheDocument();
    expect(screen.getByText("Qty 2")).toBeInTheDocument();
    expect(screen.getAllByText((_, element) => (element?.textContent ?? "").replace(/\s+/g, " ").trim() === "5 000 FCFA").length).toBe(2);
    expect(screen.getByText("Out of stock")).toBeInTheDocument();
    expect(screen.getByText("Awa Traore")).toBeInTheDocument();
    expect(screen.getByText("+22370000000")).toBeInTheDocument();
    expect(screen.getByText(/Rue 1, ACI 2000, Bamako, Gate 1, blue gate near Total/)).toBeInTheDocument();

    const text = (document.body.textContent ?? "").toLowerCase();
    expect(text).not.toMatch(/customerid/);
    expect(text).not.toMatch(/latitude/);
    expect(text).not.toMatch(/longitude/);
  });

  it("shows the note the customer left for the order", async () => {
    mockedFetchOrder.mockResolvedValue(
      buildOrder({ delivery: { ...buildOrder().delivery, note: "No spice, leave it at the door" } }),
    );
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    expect(await screen.findByText("Customer note")).toBeInTheDocument();
    expect(screen.getByText("No spice, leave it at the door")).toBeInTheDocument();
  });

  it("shows no note section when the customer left none", async () => {
    mockedFetchOrder.mockResolvedValue(buildOrder());
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    await screen.findByText("ORD-1001");
    expect(screen.queryByText("Customer note")).not.toBeInTheDocument();
  });

  it("shows the picture of each dish, or a placeholder when it has none", async () => {
    const [line] = buildOrder().lines;
    mockedFetchOrder.mockResolvedValue(
      buildOrder({
        lines: [
          { ...line, imageUrl: "https://img.test/jollof.png" },
          { ...line, productName: "Water", imageUrl: null },
        ],
      }),
    );
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    await screen.findByText("ORD-1001");
    const pictures = document.querySelectorAll("img");
    expect(pictures).toHaveLength(1);
    expect(pictures[0]).toHaveAttribute("src", "https://img.test/jollof.png");
  });

  it("opens the live rider map inside an order that is ready for pickup", async () => {
    mockedFetchOrder.mockResolvedValue(buildOrder({ status: "READY_FOR_PICKUP", statusReason: null }));
    renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

    expect(await screen.findByTestId("live-tracking-panel")).toHaveTextContent("order-1");
  });

  it.each(["PLACED", "ACCEPTED", "PREPARING", "DELIVERED", "REJECTED", "CANCELLED"] as const)(
    "shows no live rider map for an order that is %s",
    async (status) => {
      mockedFetchOrder.mockResolvedValue(buildOrder({ status }));
      renderWithClient(<OrderDetailSheet orderId="order-1" onClose={() => {}} />);

      await screen.findByText("ORD-1001");
      expect(screen.queryByTestId("live-tracking-panel")).not.toBeInTheDocument();
    },
  );
});
