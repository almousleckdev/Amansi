import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { CampaignsPage } from "./campaigns-page";
import { CouponsPage } from "./coupons-page";
import { PromotionsPage } from "./promotions-page";
import { clientFetch } from "@/lib/api/client";
import type { Campaign } from "@/lib/promotions/campaign";
import type { Coupon } from "@/lib/promotions/coupon";
import type { Promotion } from "@/lib/promotions/promotion";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>();
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const fetchMock = vi.mocked(clientFetch);

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

const base = {
  target: "FOOD",
  kind: "PERCENTAGE",
  value: 1000,
  maxDiscount: null,
  minimumOrder: null,
  funding: "VENDOR",
  platformShareBasisPoints: null,
  validFrom: "2026-10-01T00:00:00Z",
  validUntil: "2026-10-31T00:00:00Z",
  status: "ACTIVE",
  rejectionReason: null,
  pauseReason: null,
  pausedByPlatform: false,
  uses: 4,
  amountGiven: 4000,
  createdAt: "2026-09-30T00:00:00Z",
  owner: "VENDOR",
  businessId: "b1",
  businessName: "Chez Awa",
  campaignId: null,
} as const;

function promotion(overrides: Partial<Promotion>): Promotion {
  return {
    ...base,
    id: "p1",
    name: "Lunch -10%",
    description: null,
    scope: "BUSINESS",
    locationIds: [],
    audience: "EVERYONE",
    perCustomerLimit: 1,
    totalUsageLimit: null,
    totalBudget: null,
    priority: 0,
    occasion: "OTHER",
    feastId: null,
    selection: "MENU",
    itemIds: [],
    activeDays: null,
    activeFrom: null,
    activeUntil: null,
    ...overrides,
  };
}

function coupon(overrides: Partial<Coupon>): Coupon {
  return { ...base, id: "c1", code: "AWA10", description: null, usageLimitTotal: 50, usageLimitPerCustomer: 1, listed: true, ...overrides };
}

function campaign(overrides: Partial<Campaign>): Campaign {
  return {
    id: "k1",
    owner: "VENDOR",
    businessId: "b1",
    businessName: "Chez Awa",
    name: "Ramadan",
    objective: null,
    budget: null,
    validFrom: base.validFrom,
    validUntil: base.validUntil,
    status: "ACTIVE",
    pausedByPlatform: false,
    promotions: 1,
    coupons: 0,
    uses: 4,
    amountGiven: 4000,
    createdAt: base.createdAt,
    ...overrides,
  };
}

function renderWith(node: React.ReactNode) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={client}>{node}</QueryClientProvider>);
}

function mockList<T>(items: T[]) {
  fetchMock.mockImplementation(async (path: string) => {
    const url = String(path);
    if (url === "/api/restaurant/locations") return [{ id: "l1", name: "Hamdallaye" }, { id: "l2", name: "ACI" }];
    if (url === "/api/feasts") return [{ id: "f1", code: null, name: "Tabaski", startsOn: null, endsOn: null }];
    if (url === "/api/menu/products") {
      return [
        { id: "d1", name: "Yassa", basePrice: { amountMinorUnits: 3000, currency: "XOF" } },
        { id: "d2", name: "Bissap", basePrice: { amountMinorUnits: 500, currency: "XOF" } },
      ];
    }
    if (url === "/api/promotions/preview") {
      return {
        example: { dishName: "Yassa + Bissap", price: 3500, discount: 500, customerPays: 3000, restaurantReceives: 3000 },
        recentlyRaisedDishes: [],
      };
    }
    if (url.includes("?")) return { items, page: 0, size: 20, total: items.length };
    return {};
  });
}

beforeEach(() => {
  fetchMock.mockReset();
  permissions.clear();
  permissions.add("PROMOTION_READ");
  permissions.add("PROMOTION_MANAGE");
});

describe("PromotionsPage", () => {
  it("shows what each promotion takes off your sales", async () => {
    mockList([promotion({})]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("Lunch -10%")).toBeInTheDocument();
    expect(screen.getByText("10 % off your food")).toBeInTheDocument();
    expect(screen.getByText(/Used 4 times, 4 000 FCFA taken off your sales/)).toBeInTheDocument();
  });

  it("publishes a draft, and a promotion refused before with its reason shown", async () => {
    mockList([
      promotion({ status: "DRAFT" }),
      promotion({ id: "p2", name: "Half price", status: "REJECTED", rejectionReason: "Too generous" }),
    ]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("Naddina refused it: Too generous")).toBeInTheDocument();
    fireEvent.click(screen.getAllByRole("button", { name: "Publish" })[0]);
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/promotions/p1/submit", { method: "POST", body: undefined }));
    expect(screen.getAllByRole("button", { name: "Publish" })).toHaveLength(2);
  });

  it("only lets a draft, paused or refused promotion be edited", async () => {
    mockList([promotion({ status: "ACTIVE" }), promotion({ id: "p2", name: "Paused one", status: "PAUSED" })]);
    renderWith(<PromotionsPage />);

    await screen.findByText("Lunch -10%");
    expect(screen.getAllByRole("button", { name: "Edit" })).toHaveLength(1);
    expect(screen.getByRole("button", { name: "Pause" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Resume" })).toBeInTheDocument();
  });

  it("shows chosen dishes and hours, and changes them", async () => {
    mockList([
      promotion({ status: "DRAFT", selection: "DISHES", itemIds: ["d1"], activeDays: ["MONDAY", "TUESDAY"], activeFrom: "15:00:00", activeUntil: "17:00:00" }),
    ]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("On 1 chosen dish, Mon, Tue, 15:00 to 17:00")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Edit" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(await within(dialog).findByRole("checkbox", { name: /Bissap/ }));
    fireEvent.click(within(dialog).getByRole("checkbox", { name: "Tuesday" }));
    fireEvent.click(within(dialog).getByRole("button", { name: "Save" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => path === "/api/promotions/p1");
      expect(call?.[1]).toMatchObject({
        method: "PUT",
        body: { selection: "DISHES", itemIds: ["d1", "d2"], activeDays: ["MONDAY"], activeFrom: "15:00", activeUntil: "17:00" },
      });
    });
  });

  it("creates a set menu and shows what the customer pays before saving", async () => {
    mockList([]);
    renderWith(<PromotionsPage />);
    await screen.findByText("No promotion found");

    fireEvent.click(screen.getByRole("button", { name: /New promotion/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Name customers see"), { target: { value: "Full lunch" } });
    fireEvent.click(within(dialog).getByRole("combobox", { name: "What is on offer" }));
    fireEvent.click(await screen.findByRole("option", { name: "Some dishes" }));
    fireEvent.click(await within(dialog).findByRole("checkbox", { name: /Yassa/ }));
    fireEvent.click(within(dialog).getByRole("checkbox", { name: /Bissap/ }));
    fireEvent.click(within(dialog).getByRole("combobox", { name: "The discount is" }));
    fireEvent.click(await screen.findByRole("option", { name: "A set menu at one price" }));
    fireEvent.change(within(dialog).getByLabelText("Price of the menu (FCFA)"), { target: { value: "3000" } });

    expect(await within(dialog).findByText(/Yassa \+ Bissap at 3 500 FCFA: the customer pays 3 000 FCFA/)).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));
    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => path === "/api/promotions");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { kind: "SET_PRICE", value: 3000, selection: "DISHES", itemIds: ["d1", "d2"] } });
    });
  });

  it("explains a promotion paused by Naddina and does not offer to resume it", async () => {
    mockList([promotion({ status: "PAUSED", pausedByPlatform: true, pauseReason: "Misleading price" })]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("Naddina paused it. Contact us to put it back. Reason: Misleading price")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Resume" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Edit" })).toBeInTheDocument();
  });

  it("keeps the occasion and the event of a promotion made in the restaurant app", async () => {
    mockList([promotion({ status: "PAUSED", occasion: "FEAST", feastId: "f1" })]);
    renderWith(<PromotionsPage />);

    fireEvent.click(await screen.findByRole("button", { name: "Edit" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Name customers see"), { target: { value: "Tabaski" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Save" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => path === "/api/promotions/p1");
      expect(call?.[1]).toMatchObject({ method: "PUT", body: { name: "Tabaski", occasion: "FEAST", feastId: "f1" } });
    });
  });

  it("creates a draft for some locations only and asks for at least one", async () => {
    mockList([]);
    renderWith(<PromotionsPage />);
    await screen.findByText("No promotion found");

    fireEvent.click(screen.getByRole("button", { name: /New promotion/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Name customers see"), { target: { value: "ACI lunch" } });
    fireEvent.change(within(dialog).getByLabelText("Percentage"), { target: { value: "10" } });
    fireEvent.click(within(dialog).getByRole("combobox", { name: "Where it applies" }));
    fireEvent.click(await screen.findByRole("option", { name: "Some locations" }));
    expect(within(dialog).getByRole("button", { name: "Create" })).toBeDisabled();
    fireEvent.click(await within(dialog).findByRole("checkbox", { name: "ACI" }));
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path, options]) => path === "/api/promotions" && (options as { method?: string })?.method === "POST");
      expect(call?.[1]).toMatchObject({ body: { name: "ACI lunch", target: "FOOD", value: 1000, scope: "LOCATIONS", locationIds: ["l2"] } });
    });
  });

  it("shows no buttons to staff who can only read", async () => {
    permissions.delete("PROMOTION_MANAGE");
    mockList([promotion({})]);
    renderWith(<PromotionsPage />);

    await screen.findByText("Lunch -10%");
    expect(screen.queryByRole("button", { name: /New promotion/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Pause" })).not.toBeInTheDocument();
  });
});

describe("CouponsPage", () => {
  it("lists codes and creates one with the discount fixed to food", async () => {
    mockList([coupon({})]);
    renderWith(<CouponsPage />);
    expect(await screen.findByText("AWA10")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /New coupon/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Code"), { target: { value: "lunch5" } });
    fireEvent.change(within(dialog).getByLabelText("Amount (FCFA)"), { target: { value: "500" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path, options]) => path === "/api/coupons" && (options as { method?: string })?.method === "POST");
      expect(call?.[1]).toMatchObject({ body: { code: "LUNCH5", target: "FOOD", kind: "FIXED", value: 500 } });
    });
  });
});

describe("a coupon paused by Naddina", () => {
  it("cannot be resumed by the restaurant", async () => {
    mockList([coupon({ status: "PAUSED", pausedByPlatform: true })]);
    renderWith(<CouponsPage />);

    expect(await screen.findByText("Naddina paused it. Contact us to put it back.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Resume" })).not.toBeInTheDocument();
  });
});

describe("CampaignsPage", () => {
  it("explains a campaign paused by Naddina and does not offer to resume it", async () => {
    mockList([campaign({ status: "PAUSED", pausedByPlatform: true })]);
    renderWith(<CampaignsPage />);

    expect(await screen.findByText("Naddina paused it. Contact us to put it back.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Resume" })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "End" })).toBeInTheDocument();
  });

  it("pauses a campaign", async () => {
    mockList([campaign({})]);
    renderWith(<CampaignsPage />);

    fireEvent.click(await screen.findByRole("button", { name: "Pause" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/campaigns/k1/pause", { method: "POST", body: undefined }));
  });
});
