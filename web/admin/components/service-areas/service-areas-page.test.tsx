import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { ServiceAreasPage } from "./service-areas-page";
import { PlatformRulesPage } from "@/components/settings/platform-rules-page";
import { clientFetch } from "@/lib/api/client";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));

const permissions = new Set<string>(["BUSINESS_READ", "FINANCE_READ", "SUBSCRIPTION_READ"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const fetchMock = vi.mocked(clientFetch);

const rules = {
  currency: "XOF",
  commissionBasisPoints: 1500,
  minimumOrder: 5000,
  driverFee: 0,
  tiers: [
    { untilMetersExclusive: 3000, fee: 500 },
    { untilMetersExclusive: 6000, fee: 1000 },
  ],
  ramp: { fromMeters: 6000, untilMetersExclusive: 16000, feeAtStart: 1500, feeAtEnd: 2000 },
  maxDeliveryMetersExclusive: 16000,
};

const area = {
  locationId: "l1",
  businessId: "b1",
  businessName: "Chez Awa",
  locationName: "Awa Hamdallaye",
  city: "Bamako",
  province: "Bamako",
  address: "Rue 1",
  status: "OPEN",
  deliveryRadiusMeters: 10000,
};

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

function renderWith(node: React.ReactNode) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={client}>{node}</QueryClientProvider>);
}

beforeEach(() => {
  fetchMock.mockReset();
  permissions.add("FINANCE_READ");
  permissions.add("SUBSCRIPTION_READ");
  fetchMock.mockImplementation(async (path: string) => {
    const url = String(path);
    if (url.startsWith("/api/service-areas")) return { items: [area], page: 0, size: 20, total: 1 };
    if (url === "/api/settings/pricing") return rules;
    if (url === "/api/subscriptions/policy") return { monthlyFee: 10000, currency: "XOF", graceDays: 3 };
    return undefined;
  });
});

describe("ServiceAreasPage", () => {
  it("lists each location with its radius and states the delivery limit", async () => {
    renderWith(<ServiceAreasPage />);

    expect(await screen.findByText("Awa Hamdallaye")).toBeInTheDocument();
    expect(screen.getByText("10 km")).toBeInTheDocument();
    expect(await screen.findByText(/beyond 16 km by road/)).toBeInTheDocument();
  });

  it("sends the status and radius filters", async () => {
    renderWith(<ServiceAreasPage />);
    await screen.findByText("Awa Hamdallaye");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Closed" }));
    fireEvent.click(screen.getByRole("combobox", { name: "Radius" }));
    fireEvent.click(await screen.findByRole("option", { name: "5 km or more" }));

    await waitFor(() => {
      const path = String(fetchMock.mock.calls.filter(([p]) => String(p).startsWith("/api/service-areas")).at(-1)?.[0]);
      expect(path).toContain("status=CLOSED");
      expect(path).toContain("minRadiusMeters=5000");
    });
  });

  it("does not ask for the pricing rules without finance access", async () => {
    permissions.delete("FINANCE_READ");
    renderWith(<ServiceAreasPage />);
    await screen.findByText("Awa Hamdallaye");

    expect(fetchMock.mock.calls.some(([path]) => String(path) === "/api/settings/pricing")).toBe(false);
  });
});

describe("PlatformRulesPage", () => {
  it("shows the order rules, the delivery fee bands and the subscription", async () => {
    renderWith(<PlatformRulesPage />);

    expect(await screen.findByText("15 %")).toBeInTheDocument();
    expect(screen.getAllByText("5 000 FCFA").length).toBeGreaterThan(0);
    expect(screen.getByText("3 km to under 6 km")).toBeInTheDocument();
    expect(screen.getByText("16 km and further")).toBeInTheDocument();
    expect(await screen.findByText("10 000 FCFA")).toBeInTheDocument();
    expect(screen.getByText("3 days")).toBeInTheDocument();
  });

  it("leaves out the subscription without its permission", async () => {
    permissions.delete("SUBSCRIPTION_READ");
    renderWith(<PlatformRulesPage />);
    await screen.findByText("15 %");

    expect(screen.queryByText("Restaurant subscription")).not.toBeInTheDocument();
  });
});
