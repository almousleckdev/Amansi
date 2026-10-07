import { render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { SubscriptionNotice } from "./subscription-notice";
import { fetchSubscription } from "@/lib/subscription/queries";
import type { Subscription } from "@/lib/subscription/subscription";
import type { SubscriptionDetail } from "@/lib/subscription/subscription-detail";

vi.mock("@/lib/subscription/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/subscription/queries")>("@/lib/subscription/queries");
  return { ...actual, fetchSubscription: vi.fn() };
});

const fetchMock = vi.mocked(fetchSubscription);
const DAY = 86_400_000;

function detail(overrides: Partial<Subscription>): SubscriptionDetail {
  const now = Date.now();
  return {
    subscription: {
      businessId: "b",
      businessName: "Chez Awa",
      businessStatus: "ACTIVE",
      monthlyFee: 10000,
      currency: "XOF",
      dueAt: new Date(now + 20 * DAY).toISOString(),
      graceEndsAt: new Date(now + 23 * DAY).toISOString(),
      status: "CURRENT",
      suspendedForNonPayment: false,
      lastPaymentAt: null,
      ...overrides,
    },
    payments: [],
  };
}

function renderNotice() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <SubscriptionNotice />
    </QueryClientProvider>,
  );
}

describe("SubscriptionNotice", () => {
  beforeEach(() => fetchMock.mockReset());

  it("shows nothing while the payment is weeks away", async () => {
    fetchMock.mockResolvedValue(detail({}));
    renderNotice();

    await vi.waitFor(() => expect(fetchMock).toHaveBeenCalled());
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("reminds the restaurant in the last week", async () => {
    fetchMock.mockResolvedValue(detail({ dueAt: new Date(Date.now() + 3 * DAY).toISOString() }));
    renderNotice();

    expect(await screen.findByText(/Your subscription payment is due in/)).toBeInTheDocument();
  });

  it("warns during the grace period", async () => {
    fetchMock.mockResolvedValue(detail({ status: "GRACE", dueAt: new Date(Date.now() - DAY).toISOString() }));
    renderNotice();

    expect(await screen.findByText("Your subscription payment is overdue")).toBeInTheDocument();
    expect(screen.getByText(/suspended automatically/)).toBeInTheDocument();
  });

  it("tells a lapsed restaurant it is hidden from customers", async () => {
    fetchMock.mockResolvedValue(detail({ status: "LAPSED", dueAt: new Date(Date.now() - 9 * DAY).toISOString() }));
    renderNotice();

    expect(await screen.findByText("Your subscription is unpaid")).toBeInTheDocument();
    expect(screen.getByText(/hidden from customers and cannot take orders/)).toBeInTheDocument();
  });
});
