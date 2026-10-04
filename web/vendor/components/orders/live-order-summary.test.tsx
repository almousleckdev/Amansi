import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { LiveOrderSummary } from "./live-order-summary";
import { fetchOrderCounts } from "@/lib/orders/queries";
import type { OrderCounts } from "@/lib/orders/types";

vi.mock("@/lib/orders/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/orders/queries")>("@/lib/orders/queries");
  return { ...actual, fetchOrderCounts: vi.fn() };
});

const permissions = new Set<string>(["ORDER_READ"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const mockedFetchOrderCounts = vi.mocked(fetchOrderCounts);

function counts(overrides: Partial<OrderCounts> = {}): OrderCounts {
  return { PLACED: 0, ACCEPTED: 0, PREPARING: 0, READY_FOR_PICKUP: 0, REJECTED: 0, CANCELLED: 0, ...overrides };
}

function renderSummary() {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <LiveOrderSummary />
    </QueryClientProvider>,
  );
}

describe("LiveOrderSummary", () => {
  beforeEach(() => {
    mockedFetchOrderCounts.mockReset();
    permissions.clear();
    permissions.add("ORDER_READ");
  });

  it("tells the restaurant how many new paid orders are waiting for an answer", async () => {
    mockedFetchOrderCounts.mockResolvedValue(counts({ PLACED: 2 }));
    renderSummary();

    expect(await screen.findByText("2 new orders are waiting for your answer.")).toBeInTheDocument();
  });

  it("uses the singular for one order", async () => {
    mockedFetchOrderCounts.mockResolvedValue(counts({ PLACED: 1 }));
    renderSummary();

    expect(await screen.findByText("1 new order is waiting for your answer.")).toBeInTheDocument();
  });

  it("says nothing is waiting when there are no new orders", async () => {
    mockedFetchOrderCounts.mockResolvedValue(counts());
    renderSummary();

    expect(await screen.findByText("No new orders are waiting for your answer.")).toBeInTheDocument();
  });

  it("adds accepted and preparing orders together and shows the ready ones", async () => {
    mockedFetchOrderCounts.mockResolvedValue(counts({ ACCEPTED: 2, PREPARING: 3, READY_FOR_PICKUP: 4 }));
    renderSummary();

    expect(await screen.findByText("5")).toBeInTheDocument();
    expect(screen.getByText("4")).toBeInTheDocument();
    expect(screen.getByText("Being prepared")).toBeInTheDocument();
    expect(screen.getByText("Ready for pickup")).toBeInTheDocument();
  });

  it("links every tile to the active orders", async () => {
    mockedFetchOrderCounts.mockResolvedValue(counts({ PLACED: 1 }));
    renderSummary();

    await screen.findByText("1 new order is waiting for your answer.");
    for (const link of screen.getAllByRole("link")) {
      expect(link).toHaveAttribute("href", "/orders/active");
    }
    expect(screen.getAllByRole("link")).toHaveLength(3);
  });

  it("shows nothing and asks for nothing when the staff cannot read orders", () => {
    permissions.clear();
    const { container } = renderSummary();

    expect(container).toBeEmptyDOMElement();
    expect(mockedFetchOrderCounts).not.toHaveBeenCalled();
  });

  it("offers a retry when the counts cannot be loaded", async () => {
    mockedFetchOrderCounts.mockRejectedValue(new Error("boom"));
    renderSummary();

    expect(await screen.findByText(/Something went wrong/)).toBeInTheDocument();
  });
});
