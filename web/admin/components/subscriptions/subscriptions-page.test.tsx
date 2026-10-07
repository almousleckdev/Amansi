import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { SubscriptionsPage } from "./subscriptions-page";
import { clientFetch } from "@/lib/api/client";
import type { Subscription } from "@/lib/subscriptions/subscription";
import type { SubscriptionPage } from "@/lib/subscriptions/subscription-page";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["SUBSCRIPTION_READ", "SUBSCRIPTION_MANAGE"]);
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

function subscription(overrides: Partial<Subscription>): Subscription {
  return {
    businessId: "b1",
    businessName: "Chez Awa",
    businessStatus: "ACTIVE",
    monthlyFee: 10000,
    currency: "XOF",
    dueAt: "2026-10-15T10:00:00Z",
    graceEndsAt: "2026-10-18T10:00:00Z",
    status: "CURRENT",
    suspendedForNonPayment: false,
    lastPaymentAt: null,
    ...overrides,
  };
}

function page(items: Subscription[]): SubscriptionPage {
  return { items, page: 0, size: 20, total: items.length };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <SubscriptionsPage />
    </QueryClientProvider>,
  );
}

describe("SubscriptionsPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    permissions.clear();
    permissions.add("SUBSCRIPTION_READ");
    permissions.add("SUBSCRIPTION_MANAGE");
    fetchMock.mockResolvedValue(
      page([
        subscription({}),
        subscription({ businessId: "b2", businessName: "Maison Kone", status: "LAPSED", suspendedForNonPayment: true, businessStatus: "SUSPENDED", lastPaymentAt: "2026-08-15T10:00:00Z" }),
      ]),
    );
  });

  it("lists each restaurant with its status, due date and monthly fee", async () => {
    renderPage();

    expect(await screen.findByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByText("Up to date")).toBeInTheDocument();
    expect(screen.getByText("Unpaid, suspended")).toBeInTheDocument();
    expect(screen.getByText("Suspended for non-payment")).toBeInTheDocument();
    expect(screen.getAllByText("10 000 FCFA").length).toBe(2);
    expect(screen.getByText("Never")).toBeInTheDocument();
  });

  it("sends the chosen status to the API", async () => {
    renderPage();
    await screen.findByText("Chez Awa");

    fireEvent.click(screen.getByRole("combobox", { name: "Subscription" }));
    fireEvent.click(await screen.findByText("In grace period"));

    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("status=GRACE"));
  });

  it("offers to record a payment only to admins who may manage subscriptions", async () => {
    permissions.delete("SUBSCRIPTION_MANAGE");
    renderPage();
    await screen.findByText("Chez Awa");

    expect(screen.queryByRole("button", { name: "Record payment" })).not.toBeInTheDocument();
  });

  it("records a payment with the months and the reference, then refreshes the list", async () => {
    const lapsedPage = page([
      subscription({ businessId: "b2", businessName: "Maison Kone", status: "LAPSED", suspendedForNonPayment: true }),
    ]);
    fetchMock.mockImplementation(async (path: string) =>
      String(path).endsWith("/payments") ? { subscription: subscription({}), payments: [] } : lapsedPage,
    );
    renderPage();
    await screen.findByText("Maison Kone");

    fireEvent.click(screen.getByRole("button", { name: "Record payment" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText(/makes it active again straight away/)).toBeInTheDocument();
    expect(within(dialog).getByRole("button", { name: "Record payment" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Payment reference"), { target: { value: "OM-9001" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Record payment" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/payments"));
      expect(call?.[0]).toBe("/api/subscriptions/b2/payments");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { months: 1, reference: "OM-9001" } });
    });
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });
});
