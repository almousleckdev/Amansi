import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { SubscriptionsPage } from "./subscriptions-page";
import { toast } from "sonner";
import { clientFetch } from "@/lib/api/client";
import type { Subscription } from "@/lib/subscriptions/subscription";
import type { SubscriptionPage } from "@/lib/subscriptions/subscription-page";
import { ApiError } from "@/types/api-error";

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
    vi.mocked(toast.error).mockReset();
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

  async function openPaymentDialog(refusals: ApiError[]) {
    fetchMock.mockImplementation(async (path: string) => {
      if (!String(path).endsWith("/payments")) return page([subscription({})]);
      const refusal = refusals.shift();
      if (refusal) throw refusal;
      return { subscription: subscription({}), payments: [] };
    });
    renderPage();
    await screen.findByText("Chez Awa");
    fireEvent.click(screen.getByRole("button", { name: "Record payment" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Payment reference"), { target: { value: "OM-9002" } });
    return dialog;
  }

  const sentRequestIds = () =>
    fetchMock.mock.calls
      .filter(([path]) => String(path).endsWith("/payments"))
      .map(([, options]) => (options?.body as { requestId: string }).requestId);

  it("sends the same request id when a failed payment is tried again", async () => {
    const dialog = await openPaymentDialog([new ApiError({ status: 503, detail: "Unavailable" })]);

    fireEvent.click(within(dialog).getByRole("button", { name: "Record payment" }));
    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Unavailable"));
    await waitFor(() => expect(within(dialog).getByRole("button", { name: "Record payment" })).toBeEnabled());
    fireEvent.click(within(dialog).getByRole("button", { name: "Record payment" }));
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());

    const [first, second] = sentRequestIds();
    expect(first).toMatch(/^[0-9a-f-]{36}$/);
    expect(second).toBe(first);
  });

  it("explains a reference that was already used and lets the admin correct it", async () => {
    const dialog = await openPaymentDialog([
      new ApiError({ status: 409, code: "PAYMENT_REFERENCE_USED", detail: "this reference was already used" }),
    ]);

    fireEvent.click(within(dialog).getByRole("button", { name: "Record payment" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("this reference was already used"));
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("closes the dialog when the first request was already recorded with other details", async () => {
    const dialog = await openPaymentDialog([
      new ApiError({ status: 409, code: "REQUEST_ALREADY_USED", detail: "already recorded" }),
    ]);

    fireEvent.click(within(dialog).getByRole("button", { name: "Record payment" }));

    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
    expect(toast.error).toHaveBeenCalledWith("already recorded");
  });
});
