import { render, screen, fireEvent } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { OrderList } from "./order-list";
import type { VendorOrder } from "@/lib/orders/types";

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "ORD-1001",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Bamako Center" },
    delivery: {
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
    rejectedAt: null,
    cancelledAt: null,
    respondBy: new Date(Date.now() + 12 * 60_000 + 40_000).toISOString(),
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
});
