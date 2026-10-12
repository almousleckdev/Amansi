import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import {
  commissionsReport,
  ledger,
  overviewReport,
  payouts,
  platformSalesReport,
  transaction,
} from "@/lib/analytics/fixtures";
import * as queries from "@/lib/analytics/queries";
import { ApiError } from "@/types/api-error";
import { CommissionsPage } from "@/components/finance/commissions-page";
import { PayoutsPage } from "@/components/finance/payouts-page";
import { RefundsPage } from "@/components/finance/refunds-page";
import { TransactionsPage } from "@/components/finance/transactions-page";
import { OverviewPage } from "./overview-page";
import { PlatformSalesPage } from "./platform-sales-page";

vi.mock("@/lib/analytics/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/analytics/queries")>("@/lib/analytics/queries");
  return {
    ...actual,
    fetchOverview: vi.fn(),
    fetchPlatformSales: vi.fn(),
    fetchCommissions: vi.fn(),
    fetchPayouts: vi.fn(),
    fetchTransactions: vi.fn(),
    retryRefund: vi.fn(),
  };
});
vi.mock("@/components/orders/order-detail-sheet", () => ({
  OrderDetailSheet: ({ orderId }: { orderId: string | null }) => (orderId ? <div>Order sheet for {orderId}</div> : null),
}));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const granted = new Set<string>(["PAYMENT_REFUND"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => granted.has(permission), profile: { username: "admin" } }),
}));

const fetchOverview = vi.mocked(queries.fetchOverview);
const fetchPlatformSales = vi.mocked(queries.fetchPlatformSales);
const fetchCommissions = vi.mocked(queries.fetchCommissions);
const fetchPayouts = vi.mocked(queries.fetchPayouts);
const fetchTransactions = vi.mocked(queries.fetchTransactions);
const retryRefund = vi.mocked(queries.retryRefund);

function renderPage(ui: React.ReactElement) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(<QueryClientProvider client={client}>{ui}</QueryClientProvider>);
}

function text(value: string) {
  return (_: string, element: Element | null) => (element?.textContent ?? "").replace(/\s+/g, " ").trim() === value;
}

beforeEach(() => {
  vi.resetAllMocks();
  granted.clear();
  granted.add("PAYMENT_REFUND");
});

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

describe("OverviewPage", () => {
  beforeEach(() => {
    fetchOverview.mockResolvedValue(overviewReport());
  });

  it("shows what customers paid and what Naddina earned", async () => {
    renderPage(<OverviewPage />);

    expect(await screen.findByText("Average order")).toBeInTheDocument();
    expect(screen.getAllByText("Order value").length).toBeGreaterThan(0);
    expect(screen.getAllByText(text("33 000 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getAllByText("Platform earnings").length).toBeGreaterThan(0);
    expect(screen.getAllByText(text("4 500 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText("Commission and any driver fees, earned when the customer pays")).toBeInTheDocument();
    expect(screen.getByText("Active restaurants")).toBeInTheDocument();
  });

  it("shows where every unfinished order is", async () => {
    renderPage(<OverviewPage />);

    expect(await screen.findByText("Waiting for the restaurant")).toBeInTheDocument();
    expect(screen.getByText("Awaiting payment")).toBeInTheDocument();
    expect(screen.getByText("Ready for pickup")).toBeInTheDocument();
  });

  it("ranks restaurants with their fees", async () => {
    renderPage(<OverviewPage />);

    expect(await screen.findByText("Chez Bakary")).toBeInTheDocument();
    expect(screen.getByText(/4 orders · 3 600 FCFA earned by Naddina/)).toBeInTheDocument();
  });

  it("switches the chart between order value, orders and fees", async () => {
    renderPage(<OverviewPage />);

    await screen.findByText("Order value over time");
    fireEvent.click(screen.getByRole("button", { name: "Orders" }));
    expect(screen.getByText("Orders over time")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Platform earnings" }));
    expect(screen.getByText("Platform earnings over time")).toBeInTheDocument();
  });

  it("asks for the period and for the period before it", async () => {
    renderPage(<OverviewPage />);

    await screen.findByText("Average order");
    await waitFor(() => expect(fetchOverview).toHaveBeenCalledTimes(2));
    const [current, previous] = fetchOverview.mock.calls.map(([period]) => period);
    expect(previous.to < current.from).toBe(true);
  });

  it("shows the reason when the report cannot load", async () => {
    fetchOverview.mockRejectedValue(new ApiError({ status: 500, detail: "Reports are unavailable." }));
    renderPage(<OverviewPage />);

    expect(await screen.findByText("Reports are unavailable.")).toBeInTheDocument();
  });
});

describe("PlatformSalesPage", () => {
  it("ranks restaurants and dishes and names the busiest hour", async () => {
    fetchPlatformSales.mockResolvedValue(platformSalesReport());
    renderPage(<PlatformSalesPage />);

    expect(await screen.findByText("Restaurants")).toBeInTheDocument();
    expect(screen.getByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("8 sold")).toBeInTheDocument();
    expect(screen.getByText("Your busiest hour was Friday 19:00: 3 orders.")).toBeInTheDocument();
  });
});

describe("CommissionsPage", () => {
  beforeEach(() => {
    fetchCommissions.mockResolvedValue(commissionsReport());
  });

  it("shows what Naddina earned, split into commission and driver fees", async () => {
    renderPage(<CommissionsPage />);

    expect(await screen.findByText("Kept from drivers, the same for every order")).toBeInTheDocument();
    expect(screen.getAllByText("Platform earnings").length).toBeGreaterThan(0);
    expect(screen.getAllByText(text("4 500 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getAllByText("Commission").length).toBeGreaterThan(0);
    expect(screen.getByText("Paid by customers, the same for every order")).toBeInTheDocument();
    expect(screen.getAllByText("Driver fees").length).toBeGreaterThan(0);
    expect(screen.getByText("Kept from drivers, the same for every order")).toBeInTheDocument();
  });

  it("explains that delivery fees are not earnings", async () => {
    renderPage(<CommissionsPage />);

    expect(await screen.findByText(/Delivery fees collected in this period: 4 000 FCFA/)).toBeInTheDocument();
  });

  it("lists restaurants by what they earn Naddina", async () => {
    renderPage(<CommissionsPage />);

    await screen.findByText("By restaurant");
    const rows = screen.getAllByRole("row").slice(1);
    expect(rows[0]).toHaveTextContent("Chez Awa");
    expect(rows[0]).toHaveTextContent("3 600 FCFA");
    expect(rows[1]).toHaveTextContent("Chez Bakary");
    expect(rows[1]).toHaveTextContent("900 FCFA");
  });
});

describe("PayoutsPage", () => {
  it("shows what is owed in total and per restaurant, and that nothing was paid out", async () => {
    fetchPayouts.mockResolvedValue(payouts());
    renderPage(<PayoutsPage />);

    expect(await screen.findByText("Owed to restaurants")).toBeInTheDocument();
    expect(screen.getAllByText(text("26 999 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText("Paid out so far")).toBeInTheDocument();
    const rows = screen.getAllByRole("row").slice(1);
    expect(rows[0]).toHaveTextContent("Chez Awa");
    expect(rows[0]).toHaveTextContent("17 000 FCFA");
  });

  it("asks for the next page", async () => {
    fetchPayouts.mockResolvedValue(payouts({ total: 45 }));
    renderPage(<PayoutsPage />);

    await screen.findByText("Owed to restaurants");
    fetchPayouts.mockClear();
    fireEvent.click(screen.getByRole("button", { name: "Next" }));

    await waitFor(() => expect(fetchPayouts).toHaveBeenCalledWith(1, 20));
  });

  it("invites nothing when no restaurant has sold yet", async () => {
    fetchPayouts.mockResolvedValue(payouts({ items: [], total: 0, awaitingPayoutTotal: 0 }));
    renderPage(<PayoutsPage />);

    expect(await screen.findByText("No balances yet")).toBeInTheDocument();
  });
});

describe("TransactionsPage", () => {
  beforeEach(() => {
    fetchTransactions.mockResolvedValue(ledger());
  });

  it("lists every payment with its restaurant, provider reference and status", async () => {
    renderPage(<TransactionsPage />);

    expect(await screen.findByText("AMS-ONE")).toBeInTheDocument();
    expect(screen.getAllByText("Chez Awa").length).toBeGreaterThan(0);
    expect(screen.getByText("pi_one")).toBeInTheDocument();
    expect(screen.getByText("Paid", { selector: "span" })).toBeInTheDocument();
    expect(screen.getByText("Refund failed")).toBeInTheDocument();
  });

  it("offers filters for paid, refunds and unpaid", async () => {
    renderPage(<TransactionsPage />);

    await screen.findByText("AMS-ONE");
    fetchTransactions.mockClear();
    fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
    fireEvent.click(await screen.findByText("Unpaid or failed"));

    await waitFor(() => expect(fetchTransactions).toHaveBeenCalled());
    expect(fetchTransactions.mock.calls[0][0].statuses).toEqual(["PENDING", "FAILED"]);
  });

  it("does not offer to retry a refund on the transactions page", async () => {
    renderPage(<TransactionsPage />);

    await screen.findByText("AMS-ONE");
    expect(screen.queryByRole("button", { name: "Retry refund" })).not.toBeInTheDocument();
  });

  it("opens the order of a payment", async () => {
    renderPage(<TransactionsPage />);

    fireEvent.click(await screen.findByText("AMS-ONE"));

    expect(screen.getByText("Order sheet for order-1")).toBeInTheDocument();
  });
});

describe("RefundsPage", () => {
  beforeEach(() => {
    fetchTransactions.mockResolvedValue(ledger());
  });

  it("asks for refund payments only", async () => {
    renderPage(<RefundsPage />);

    await screen.findByText("AMS-ONE");
    expect(fetchTransactions.mock.calls[0][0].statuses).toEqual(["REFUND_PENDING", "REFUNDED", "REFUND_FAILED"]);
  });

  it("counts the refunds that failed and need a retry", async () => {
    renderPage(<RefundsPage />);

    expect(await screen.findByText("Refunds that failed")).toBeInTheDocument();
    expect(screen.getByText("Need an admin to retry them")).toBeInTheDocument();
  });

  it("retries a failed refund and reloads the list", async () => {
    retryRefund.mockResolvedValue({});
    renderPage(<RefundsPage />);

    await screen.findByText("AMS-THREE");
    fetchTransactions.mockClear();
    fireEvent.click(screen.getByRole("button", { name: "Retry refund" }));

    await waitFor(() => expect(retryRefund).toHaveBeenCalledWith("pay-3"));
    await waitFor(() => expect(fetchTransactions).toHaveBeenCalled());
  });

  it("offers a retry only for failed refunds", async () => {
    fetchTransactions.mockResolvedValue(ledger({ items: [transaction({ status: "REFUNDED" })] }));
    renderPage(<RefundsPage />);

    await screen.findByText("AMS-ONE");
    expect(screen.queryByRole("button", { name: "Retry refund" })).not.toBeInTheDocument();
  });

  it("hides the retry from admins who cannot refund", async () => {
    granted.clear();
    renderPage(<RefundsPage />);

    await screen.findByText("AMS-THREE");
    expect(screen.queryByRole("button", { name: "Retry refund" })).not.toBeInTheDocument();
  });

  it("filters to the failed refunds", async () => {
    renderPage(<RefundsPage />);

    await screen.findByText("AMS-ONE");
    fetchTransactions.mockClear();
    fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
    fireEvent.click(await screen.findByText("Failed"));

    await waitFor(() => expect(fetchTransactions).toHaveBeenCalled());
    expect(fetchTransactions.mock.calls[0][0].statuses).toEqual(["REFUND_FAILED"]);
  });
});
