import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { DeliverySettingsPage } from "./delivery-settings-page";
import { fetchLocations } from "@/lib/restaurant/queries";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";

let canManage = true;

vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: () => canManage }),
}));
vi.mock("@/lib/restaurant/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/restaurant/queries")>("@/lib/restaurant/queries");
  return { ...actual, fetchLocations: vi.fn() };
});

const mockedFetch = vi.mocked(fetchLocations);

function location(overrides: Partial<RestaurantLocation> = {}): RestaurantLocation {
  return {
    id: "l-1",
    name: "Hamdallaye",
    address: "Rue 20",
    city: "Bamako",
    province: "Bamako",
    latitude: 12.6,
    longitude: -8,
    status: "OPEN",
    deliveryRadiusMeters: 3000,
    bookingCapacityPerSlot: 10,
    openingHours: [],
    ...overrides,
  };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <DeliverySettingsPage />
    </QueryClientProvider>,
  );
}

describe("DeliverySettingsPage", () => {
  beforeEach(() => {
    canManage = true;
    mockedFetch.mockReset();
  });

  it("shows the delivery radius of every location", async () => {
    mockedFetch.mockResolvedValue([location(), location({ id: "l-2", name: "ACI", deliveryRadiusMeters: 1500 })]);

    renderPage();

    expect(await screen.findByText("Delivers within 3 km")).toBeInTheDocument();
    expect(screen.getByText("Delivers within 1.5 km")).toBeInTheDocument();
  });

  it("links to the locations page to change the radius when the staff member may manage locations", async () => {
    mockedFetch.mockResolvedValue([location()]);

    renderPage();

    expect(await screen.findByRole("link", { name: "Change radius" })).toHaveAttribute("href", "/restaurant/locations");
  });

  it("hides the link from staff who cannot manage locations", async () => {
    canManage = false;
    mockedFetch.mockResolvedValue([location()]);

    renderPage();

    await screen.findByText("Delivers within 3 km");
    expect(screen.queryByRole("link", { name: "Change radius" })).toBeNull();
  });

  it("explains that the platform sets the delivery fee", async () => {
    mockedFetch.mockResolvedValue([]);

    renderPage();

    expect(screen.getByText(/delivery fee is set by the platform/i)).toBeInTheDocument();
    expect(await screen.findByText("No locations")).toBeInTheDocument();
  });
});
