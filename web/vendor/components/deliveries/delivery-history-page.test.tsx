import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { DeliveryHistoryPage } from "./delivery-history-page";
import { fetchDeliveries } from "@/lib/deliveries/queries";
import type { VendorDelivery } from "@/lib/deliveries/vendor-delivery";

vi.mock("@/lib/deliveries/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/deliveries/queries")>("@/lib/deliveries/queries");
  return { ...actual, fetchDeliveries: vi.fn() };
});

const mockedFetch = vi.mocked(fetchDeliveries);

function delivery(overrides: Partial<VendorDelivery> = {}): VendorDelivery {
  return {
    deliveryId: "d-1",
    orderId: "o-1",
    orderReference: "AMS-1A2B3C4D",
    status: "DELIVERED",
    driverFirstName: "Mamadou",
    dropoffLandmark: "blue gate",
    dropoffNeighborhood: "Sebenikoro",
    itemCount: 2,
    distanceMeters: 3200,
    createdAt: "2026-10-07T10:00:00Z",
    assignedAt: "2026-10-07T10:02:00Z",
    pickedUpAt: "2026-10-07T10:15:00Z",
    deliveredAt: "2026-10-07T10:35:00Z",
    ...overrides,
  };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <DeliveryHistoryPage />
    </QueryClientProvider>,
  );
}

describe("DeliveryHistoryPage", () => {
  beforeEach(() => {
    mockedFetch.mockReset();
  });

  it("lists each delivery with its rider first name, address, distance and status", async () => {
    mockedFetch.mockResolvedValue({ items: [delivery()], page: 0, size: 20, total: 1 });

    renderPage();

    expect(await screen.findByText("AMS-1A2B3C4D")).toBeInTheDocument();
    expect(screen.getByText("Mamadou")).toBeInTheDocument();
    expect(screen.getByText("blue gate, Sebenikoro")).toBeInTheDocument();
    expect(screen.getByText("3.2 km")).toBeInTheDocument();
    expect(screen.getAllByText("Delivered")).toHaveLength(2);
  });

  it("shows a dash while no rider has taken the delivery", async () => {
    mockedFetch.mockResolvedValue({
      items: [delivery({ status: "UNASSIGNED", driverFirstName: null, pickedUpAt: null, deliveredAt: null })],
      page: 0,
      size: 20,
      total: 1,
    });

    renderPage();

    expect(await screen.findByText("Finding a rider")).toBeInTheDocument();
    expect(screen.getAllByText("-").length).toBeGreaterThanOrEqual(3);
  });

  it("says so when there is no delivery yet", async () => {
    mockedFetch.mockResolvedValue({ items: [], page: 0, size: 20, total: 0 });

    renderPage();

    expect(await screen.findByText("No deliveries yet")).toBeInTheDocument();
  });

  it("offers a retry when loading fails", async () => {
    mockedFetch.mockImplementation(() => Promise.reject(new Error("boom")));

    renderPage();

    expect(await screen.findByRole("button", { name: "Try again" })).toBeInTheDocument();
  });
});
