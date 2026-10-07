import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { OrderTimeline, timelineSteps } from "./order-timeline";
import type { VendorOrder } from "@/lib/orders/vendor-order";

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "ORD-1",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Bamako Center" },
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
    lines: [],
    subtotal: { amountMinorUnits: 0, currency: "XOF" },
    placedAt: "2026-09-26T12:00:00Z",
    paidAt: "2026-09-26T12:00:30Z",
    acceptedAt: null,
    preparingAt: null,
    readyAt: null,
    deliveredAt: null,
    rejectedAt: null,
    cancelledAt: null,
    respondBy: null,
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

describe("timelineSteps", () => {
  it("shows the steps still to come for an order in progress", () => {
    const steps = timelineSteps(buildOrder({ status: "ACCEPTED", acceptedAt: "2026-09-26T12:02:00Z" }));

    expect(steps.map((step) => [step.label, step.tone])).toEqual([
      ["Order placed", "done"],
      ["Paid", "done"],
      ["Accepted", "done"],
      ["Preparing", "next"],
      ["Ready for pickup", "next"],
      ["Delivered", "next"],
    ]);
  });

  it("completes every step for a delivered order", () => {
    const steps = timelineSteps(
      buildOrder({
        status: "DELIVERED",
        acceptedAt: "2026-09-26T12:02:00Z",
        preparingAt: "2026-09-26T12:05:00Z",
        readyAt: "2026-09-26T12:20:00Z",
        deliveredAt: "2026-09-26T12:45:00Z",
      }),
    );

    expect(steps.map((step) => [step.label, step.tone])).toEqual([
      ["Order placed", "done"],
      ["Paid", "done"],
      ["Accepted", "done"],
      ["Preparing", "done"],
      ["Ready for pickup", "done"],
      ["Delivered", "done"],
    ]);
  });

  it("stops at the rejection for a rejected order", () => {
    const steps = timelineSteps(buildOrder({ status: "REJECTED", rejectedAt: "2026-09-26T12:03:00Z" }));

    expect(steps.map((step) => step.label)).toEqual(["Order placed", "Paid", "Rejected"]);
    expect(steps.at(-1)?.tone).toBe("stop");
  });

  it("keeps the steps that happened before a cancellation", () => {
    const steps = timelineSteps(
      buildOrder({ status: "CANCELLED", acceptedAt: "2026-09-26T12:02:00Z", cancelledAt: "2026-09-26T12:10:00Z" }),
    );

    expect(steps.map((step) => step.label)).toEqual(["Order placed", "Paid", "Accepted", "Cancelled"]);
  });
});

describe("OrderTimeline", () => {
  it("writes when each step happened and which ones are still to come", () => {
    render(<OrderTimeline order={buildOrder({ status: "ACCEPTED", acceptedAt: "2026-09-26T12:02:00Z" })} />);

    expect(screen.getByRole("list", { name: "Order progress" })).toBeInTheDocument();
    expect(screen.getByText("Accepted")).toBeInTheDocument();
    expect(screen.getAllByText("Not yet")).toHaveLength(3);
  });
});
