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
  funding: "PLATFORM",
  platformShareBasisPoints: null,
  validFrom: "2026-10-01T00:00:00Z",
  validUntil: "2026-10-31T00:00:00Z",
  status: "ACTIVE",
  rejectionReason: null,
  pauseReason: null,
  uses: 3,
  amountGiven: 3000,
  createdAt: "2026-09-30T00:00:00Z",
  owner: "PLATFORM",
  businessId: null,
  businessName: null,
  campaignId: null,
} as const;

function promotion(overrides: Partial<Promotion>): Promotion {
  return {
    ...base,
    id: "p1",
    name: "Free week",
    description: null,
    scope: "PLATFORM_WIDE",
    locationIds: [],
    audience: "EVERYONE",
    perCustomerLimit: null,
    totalUsageLimit: null,
    totalBudget: null,
    priority: 0,
    selection: "MENU",
    itemIds: [],
    activeDays: null,
    activeFrom: null,
    activeUntil: null,
    ...overrides,
  };
}

function coupon(overrides: Partial<Coupon>): Coupon {
  return { ...base, id: "c1", code: "WELCOME10", description: null, usageLimitTotal: 100, usageLimitPerCustomer: 1, listed: true, ...overrides };
}

function campaign(overrides: Partial<Campaign>): Campaign {
  return {
    id: "k1",
    owner: "PLATFORM",
    businessId: null,
    businessName: null,
    name: "Weekend",
    objective: null,
    budget: 100000,
    validFrom: base.validFrom,
    validUntil: base.validUntil,
    status: "ACTIVE",
    promotions: 2,
    coupons: 1,
    uses: 5,
    amountGiven: 7500,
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
    if (url.includes("?")) return { items, page: 0, size: 20, total: items.length };
    return {};
  });
}

beforeEach(() => {
  fetchMock.mockReset();
  permissions.clear();
  ["PROMOTION_READ", "PROMOTION_MANAGE"].forEach((permission) => permissions.add(permission));
});

describe("PromotionsPage", () => {
  it("shows what each promotion does, who made it and what it cost", async () => {
    mockList([
      promotion({}),
      promotion({ id: "p2", name: "Lunch deal", owner: "VENDOR", funding: "VENDOR", businessName: "Chez Awa", status: "ENDED", kind: "FIXED", value: 1500, selection: "DISHES", itemIds: ["d1", "d2"], activeDays: ["MONDAY"], activeFrom: "15:00:00", activeUntil: "17:00:00" }),
    ]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("Free week")).toBeInTheDocument();
    expect(screen.getByText("10 % off the food")).toBeInTheDocument();
    expect(screen.getByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByText("1 500 FCFA off the food")).toBeInTheDocument();
    expect(screen.getByText("On 2 chosen dishes, Mon, 15:00 to 17:00")).toBeInTheDocument();
    expect(screen.getAllByText(/Used 3 times, 3 000 FCFA given/).length).toBe(2);
  });

  it("asks the backend for the filters that are on", async () => {
    mockList([promotion({})]);
    renderWith(<PromotionsPage />);
    await screen.findByText("Free week");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Paused" }));
    fireEvent.click(screen.getByRole("combobox", { name: "Made by" }));
    fireEvent.click(await screen.findByRole("option", { name: "Restaurant" }));

    await waitFor(() => {
      const path = String(fetchMock.mock.calls.filter(([p]) => String(p).startsWith("/api/promotions?")).at(-1)?.[0]);
      expect(path).toContain("status=PAUSED");
      expect(path).toContain("owner=VENDOR");
    });
  });

  it("pauses a restaurant's promotion with a reason the restaurant will see", async () => {
    mockList([promotion({ owner: "VENDOR", funding: "VENDOR" })]);
    renderWith(<PromotionsPage />);

    fireEvent.click(await screen.findByRole("button", { name: "Pause" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByRole("button", { name: "Pause" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Reason"), { target: { value: "Misleading price" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Pause" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/promotions/p1/pause", { method: "POST", body: { reason: "Misleading price" } }),
    );
  });

  it("pauses a promotion of Naddina at once", async () => {
    mockList([promotion({})]);
    renderWith(<PromotionsPage />);

    fireEvent.click(await screen.findByRole("button", { name: "Pause" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/promotions/p1/pause", { method: "POST", body: undefined }));
  });

  it("shows why a promotion was paused and never asks to approve one", async () => {
    mockList([promotion({ owner: "VENDOR", funding: "VENDOR", status: "PAUSED", pauseReason: "Misleading price" })]);
    renderWith(<PromotionsPage />);

    expect(await screen.findByText("Paused by Naddina: Misleading price")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /Approve|Refuse/ })).not.toBeInTheDocument();
  });

  it("offers Go live on a draft of Naddina and Edit, but never Edit on a restaurant's promotion", async () => {
    mockList([
      promotion({ status: "DRAFT" }),
      promotion({ id: "p2", name: "Awa paused", owner: "VENDOR", funding: "VENDOR", status: "PAUSED" }),
    ]);
    renderWith(<PromotionsPage />);

    await screen.findByText("Free week");
    expect(screen.getByRole("button", { name: "Go live" })).toBeInTheDocument();
    expect(screen.getAllByRole("button", { name: "Edit" })).toHaveLength(1);
    expect(screen.getByRole("button", { name: "Resume" })).toBeInTheDocument();
  });

  it("creates a promotion with the percentage stored in basis points", async () => {
    mockList([]);
    renderWith(<PromotionsPage />);
    await screen.findByText("No promotion found");

    fireEvent.click(screen.getByRole("button", { name: /New promotion/ }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByRole("button", { name: "Create" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Name customers see"), { target: { value: "Free week" } });
    fireEvent.change(within(dialog).getByLabelText("Percentage"), { target: { value: "12.5" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path, options]) => path === "/api/promotions" && (options as { method?: string })?.method === "POST");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { name: "Free week", target: "FOOD", kind: "PERCENTAGE", value: 1250, audience: "EVERYONE" } });
    });
  });

  it("shows no create or action buttons to an admin who can only read", async () => {
    permissions.delete("PROMOTION_MANAGE");
    mockList([promotion({})]);
    renderWith(<PromotionsPage />);

    await screen.findByText("Free week");
    expect(screen.queryByRole("button", { name: /New promotion/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Pause" })).not.toBeInTheDocument();
  });
});

describe("CouponsPage", () => {
  it("lists codes with their usage and creates one in capitals", async () => {
    mockList([coupon({})]);
    renderWith(<CouponsPage />);

    expect(await screen.findByText("WELCOME10")).toBeInTheDocument();
    expect(screen.getByText(/Used 3 of 100 times/)).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /New coupon/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Code"), { target: { value: "no" } });
    expect(within(dialog).getByRole("button", { name: "Create" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Code"), { target: { value: "save500" } });
    fireEvent.change(within(dialog).getByLabelText("Amount (FCFA)"), { target: { value: "500" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path, options]) => path === "/api/coupons" && (options as { method?: string })?.method === "POST");
      expect(call?.[1]).toMatchObject({ body: { code: "SAVE500", kind: "FIXED", value: 500 } });
    });
  });
});

describe("CampaignsPage", () => {
  it("shows what a campaign cost and pauses it", async () => {
    mockList([campaign({})]);
    renderWith(<CampaignsPage />);

    expect(await screen.findByText("Weekend")).toBeInTheDocument();
    expect(screen.getByText(/2 promotions, 1 coupon\. Used 5 times, 7 500 FCFA given of a 100 000 FCFA budget/)).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Pause" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/campaigns/k1/pause", { method: "POST", body: undefined }));
  });

  it("offers Resume on a paused campaign and nothing on an ended one", async () => {
    mockList([campaign({ status: "PAUSED" }), campaign({ id: "k2", name: "Old", status: "ENDED" })]);
    renderWith(<CampaignsPage />);

    await screen.findByText("Weekend");
    expect(screen.getAllByRole("button", { name: "Resume" })).toHaveLength(1);
    expect(screen.getAllByRole("button", { name: "End" })).toHaveLength(1);
  });

  it("creates a campaign", async () => {
    mockList([]);
    renderWith(<CampaignsPage />);
    await screen.findByText("No campaign found");

    fireEvent.click(screen.getByRole("button", { name: /New campaign/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Name"), { target: { value: "Free Delivery Weekend" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Create" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path, options]) => path === "/api/campaigns" && (options as { method?: string })?.method === "POST");
      expect(call?.[1]).toMatchObject({ body: { name: "Free Delivery Weekend", objective: null, budget: null } });
    });
  });
});
