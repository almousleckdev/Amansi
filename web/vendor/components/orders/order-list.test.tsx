import { render, screen, fireEvent } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { OrderList } from "./order-list";
import type { VendorOrder } from "@/lib/orders/vendor-order";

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
    respondBy: new Date(Date.now() + 12 * 60_000 + 40_000).toISOString(),
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function normalize(text: string): string {
  return text.replace(/\s+/g, " ").trim();
}

describe("OrderList", () => {
  it("renders one row per order with reference, location, subtotal, status and countdown for PLACED", () => {
    const order = buildOrder();
    render(<OrderList orders={[order]} onSelect={() => {}} />);

    expect(screen.getByText("ORD-1001")).toBeInTheDocument();
    expect(screen.getByText("Bamako Center")).toBeInTheDocument();
    expect(screen.getByText((_, element) => normalize(element?.textContent ?? "") === "5 000 FCFA")).toBeInTheDocument();
    expect(screen.getByText("New")).toBeInTheDocument();
    expect(screen.getByText(/Respond within/)).toBeInTheDocument();
  });

  it("does not render a countdown for a non-PLACED order", () => {
    const order = buildOrder({ status: "ACCEPTED", respondBy: null, acceptedAt: "2026-09-26T12:01:00Z" });
    render(<OrderList orders={[order]} onSelect={() => {}} />);

    expect(screen.queryByText(/Respond within/)).not.toBeInTheDocument();
    expect(screen.queryByText(/Waiting for refresh/)).not.toBeInTheDocument();
  });

  it("calls onSelect with the clicked order", () => {
    const order = buildOrder();
    const onSelect = vi.fn();
    render(<OrderList orders={[order]} onSelect={onSelect} />);

    fireEvent.click(screen.getByText("ORD-1001"));

    expect(onSelect).toHaveBeenCalledWith(order);
  });

  it("renders nothing but the table header for an empty list", () => {
    render(<OrderList orders={[]} onSelect={() => {}} />);

    expect(screen.getByText("Reference")).toBeInTheDocument();
    expect(screen.queryByRole("row")).toBeInTheDocument();
    expect(screen.getAllByRole("row")).toHaveLength(1);
  });

  it("shows how long ago the order was paid", () => {
    const paidAt = new Date(Date.now() - 12 * 60_000).toISOString();
    render(<OrderList orders={[buildOrder({ paidAt })]} onSelect={() => {}} />);

    expect(screen.getByText("12 min ago")).toBeInTheDocument();
  });

  it("marks an order whose customer left a note", () => {
    const { rerender } = render(<OrderList orders={[buildOrder()]} onSelect={() => {}} />);
    expect(screen.queryByLabelText("The customer left a note")).not.toBeInTheDocument();

    rerender(
      <OrderList
        orders={[buildOrder({ delivery: { ...buildOrder().delivery, note: "No spice" } })]}
        onSelect={() => {}}
      />,
    );
    expect(screen.getByLabelText("The customer left a note")).toBeInTheDocument();
  });

  it("shows the pictures of up to three dishes and counts the others", () => {
    const [line] = buildOrder().lines;
    const lines = ["a", "b", "c", "d", "e"].map((name) => ({ ...line, productName: name, imageUrl: `https://img.test/${name}.png` }));
    render(<OrderList orders={[buildOrder({ lines })]} onSelect={() => {}} />);

    expect(document.querySelectorAll("img")).toHaveLength(3);
    expect(screen.getByText("+2")).toBeInTheDocument();
  });

  it("highlights the orders that wait for an answer", () => {
    render(
      <OrderList
        orders={[buildOrder(), buildOrder({ id: "order-2", reference: "ORD-1002", status: "ACCEPTED", respondBy: null })]}
        onSelect={() => {}}
      />,
    );

    expect(screen.getByText("ORD-1001").closest("tr")).toHaveClass("bg-primary/5");
    expect(screen.getByText("ORD-1002").closest("tr")).not.toHaveClass("bg-primary/5");
  });
});
