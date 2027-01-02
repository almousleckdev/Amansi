import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { customersReport, earningsReport, ledger, salesReport } from "@/lib/analytics/fixtures";
import * as queries from "@/lib/analytics/queries";
import { ApiError } from "@/types/api-error";
import { CustomersPage } from "./customers-page";
import { EarningsPage } from "./earnings-page";
import { PayoutsPage } from "./payouts-page";
import { SalesPage } from "./sales-page";
import { TransactionsPage } from "./transactions-page";

vi.mock("@/lib/analytics/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/analytics/queries")>("@/lib/analytics/queries");
  return {
    ...actual,
    fetchSales: vi.fn(),
    fetchCustomers: vi.fn(),
    fetchEarnings: vi.fn(),
    fetchTransactions: vi.fn(),
  };
});
vi.mock("@/components/orders/order-detail-sheet", () => ({
  OrderDetailSheet: ({ orderId }: { orderId: string | null }) => (orderId ? <div>Order sheet for {orderId}</div> : null),
}));

const fetchSales = vi.mocked(queries.fetchSales);
const fetchCustomers = vi.mocked(queries.fetchCustomers);
const fetchEarnings = vi.mocked(queries.fetchEarnings);
const fetchTransactions = vi.mocked(queries.fetchTransactions);

function renderPage(ui: React.ReactElement) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(<QueryClientProvider client={client}>{ui}</QueryClientProvider>);
}

function text(value: string) {
  return (_: string, element: Element | null) => (element?.textContent ?? "").replace(/\s+/g, " ").trim() === value;
}

beforeEach(() => {
  vi.resetAllMocks();
});

describe("SalesPage", () => {
  beforeEach(() => {
    fetchSales.mockResolvedValue(salesReport());
  });

  it("shows the four headline figures with their change", async () => {
    renderPage(<SalesPage />);

    expect(await screen.findByText("Average order")).toBeInTheDocument();
    expect(screen.getAllByText("Food sales").length).toBeGreaterThan(0);
    expect(screen.getAllByText(text("15 000 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getAllByText(text("3 750 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText("Refunded")).toBeInTheDocument();
    expect(screen.getAllByText("50%").length).toBeGreaterThan(0);
  });

  it("asks for the period and for the period before it", async () => {
    renderPage(<SalesPage />);

    await screen.findByText("Average order");
    await waitFor(() => expect(fetchSales).toHaveBeenCalledTimes(2));
    const [current, previous] = fetchSales.mock.calls.map(([period]) => period);
    expect(previous.to < current.from).toBe(true);
  });

  it("names the busiest hour and ranks the dishes", async () => {
    renderPage(<SalesPage />);

    expect(await screen.findByText("Your busiest hour was Friday 19:00: 3 orders.")).toBeInTheDocument();
    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("7 sold")).toBeInTheDocument();
    expect(screen.getByText("Awa Hamdallaye")).toBeInTheDocument();
  });

  it("splits the sales between delivery and the tables", async () => {
    renderPage(<SalesPage />);
    expect(await screen.findByText("Delivery and at the table")).toBeInTheDocument();
    expect(screen.getByText("3 orders")).toBeInTheDocument();
    expect(screen.getByText("1 order")).toBeInTheDocument();
  });

  it("switches the chart between food sales and orders", async () => {
    renderPage(<SalesPage />);

    await screen.findByText("Food sales over time");
    fireEvent.click(screen.getByRole("button", { name: "Orders" }));

    expect(screen.getByText("Orders over time")).toBeInTheDocument();
  });

  it("asks again when the period changes", async () => {
    renderPage(<SalesPage />);

    await screen.findByText("Food sales over time");
    fetchSales.mockClear();
    fireEvent.click(screen.getByRole("button", { name: "7 days" }));

    await waitFor(() => expect(fetchSales).toHaveBeenCalled());
  });

  it("shows the reason and a retry when the report cannot load", async () => {
    fetchSales.mockRejectedValue(new ApiError({ status: 500, detail: "Reports are unavailable." }));
    renderPage(<SalesPage />);

    expect(await screen.findByText("Reports are unavailable.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /Try again|Retry/i })).toBeInTheDocument();
  });
});

describe("CustomersPage", () => {
  it("splits customers into new and returning", async () => {
    fetchCustomers.mockResolvedValue(customersReport());
    renderPage(<CustomersPage />);

    expect(await screen.findByText("Orders per customer")).toBeInTheDocument();
    expect(screen.getAllByText("New customers").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Returning customers").length).toBeGreaterThan(0);
    expect(screen.getByText("33% of your customers")).toBeInTheDocument();
    expect(screen.getByText("1,3")).toBeInTheDocument();
    expect(screen.getByText("Ordered once")).toBeInTheDocument();
    expect(screen.getByText("2 customers")).toBeInTheDocument();
  });

  it("invites a longer period when nobody ordered", async () => {
    fetchCustomers.mockResolvedValue(customersReport({ current: { unique: 0, newCustomers: 0, returning: 0 } }));
    renderPage(<CustomersPage />);

    expect(await screen.findByText("No customers in this period")).toBeInTheDocument();
  });

  it("never shows who the customers are", async () => {
    fetchCustomers.mockResolvedValue(customersReport());
    renderPage(<CustomersPage />);

    await screen.findByText("Orders per customer");
    expect((document.body.textContent ?? "").toLowerCase()).not.toMatch(/phone|\+223|customerid/);
  });
});

describe("EarningsPage", () => {
  beforeEach(() => {
    fetchEarnings.mockResolvedValue(earningsReport());
  });

  it("leads with the net earnings and what was kept and refunded", async () => {
    renderPage(<EarningsPage />);

    expect(await screen.findByText("Net earnings in this period")).toBeInTheDocument();
    expect(screen.getAllByText(text("15 000 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText("Kept after refunds")).toBeInTheDocument();
    expect(screen.getByText("Refunded to customers")).toBeInTheDocument();
  });

  it("shows the lifetime earnings next to the period", async () => {
    renderPage(<EarningsPage />);

    expect(await screen.findByText("Earned since you joined")).toBeInTheDocument();
    expect(screen.getAllByText(text("17 000 FCFA")).length).toBeGreaterThan(0);
  });

  it("splits earnings by location only when there are several", async () => {
    renderPage(<EarningsPage />);
    expect(await screen.findByText("By location")).toBeInTheDocument();
  });

  it("hides the location split for a single location", async () => {
    fetchEarnings.mockResolvedValue(earningsReport({ locations: [{ id: "loc-1", name: "Only", orders: 1, foodSales: 1 }] }));
    renderPage(<EarningsPage />);

    await screen.findByText("Net earnings in this period");
    expect(screen.queryByText("By location")).not.toBeInTheDocument();
  });

  it("explains how earnings are counted", async () => {
    renderPage(<EarningsPage />);

    expect(await screen.findByText("How earnings are counted")).toBeInTheDocument();
    expect(screen.getByText(/You keep the full price of every dish/)).toBeInTheDocument();
  });
});

describe("PayoutsPage", () => {
  it("shows the balance and says no payout was made yet", async () => {
    fetchEarnings.mockResolvedValue(earningsReport());
    renderPage(<PayoutsPage />);

    expect(await screen.findByText("Awaiting payout")).toBeInTheDocument();
    expect(screen.getAllByText(text("17 000 FCFA")).length).toBeGreaterThan(0);
    expect(screen.getByText("No payouts yet")).toBeInTheDocument();
    expect(screen.getByText("Paid out so far")).toBeInTheDocument();
    expect(screen.getAllByText(text("0 FCFA")).length).toBeGreaterThan(0);
  });
});

describe("TransactionsPage", () => {
  beforeEach(() => {
    fetchTransactions.mockResolvedValue(ledger());
  });

  it("lists payments with what the customer paid and the restaurant's share", async () => {
    renderPage(<TransactionsPage />);

    expect(await screen.findByText("AMS-ONE")).toBeInTheDocument();
    expect(screen.getByText(text("6 550 FCFA"))).toBeInTheDocument();
    expect(screen.getByText(text("5 000 FCFA"))).toBeInTheDocument();
    expect(screen.getAllByText("Paid").length).toBeGreaterThan(1);
    expect(screen.getAllByText("Refunded").length).toBeGreaterThan(1);
  });

  it("totals what was collected and given back", async () => {
    renderPage(<TransactionsPage />);

    expect(await screen.findByText("Collected from customers")).toBeInTheDocument();
    expect(screen.getByText(text("16 650 FCFA"))).toBeInTheDocument();
    expect(screen.getByText("3 payments")).toBeInTheDocument();
    expect(screen.getByText("1 refund")).toBeInTheDocument();
  });

  it("filters to refunds", async () => {
    renderPage(<TransactionsPage />);

    await screen.findByText("AMS-ONE");
    fetchTransactions.mockClear();
    fireEvent.click(screen.getByRole("button", { name: "Refunded" }));

    await waitFor(() => expect(fetchTransactions).toHaveBeenCalled());
    expect(fetchTransactions.mock.calls[0][0].statuses).toEqual(["REFUNDED", "REFUND_PENDING", "REFUND_FAILED"]);
    expect(fetchTransactions.mock.calls[0][0].page).toBe(0);
  });

  it("opens the order of a payment", async () => {
    renderPage(<TransactionsPage />);

    fireEvent.click(await screen.findByText("AMS-ONE"));

    expect(screen.getByText("Order sheet for order-1")).toBeInTheDocument();
  });

  it("invites the restaurant to pick another period when there is no payment", async () => {
    fetchTransactions.mockResolvedValue(ledger({ items: [], total: 0 }));
    renderPage(<TransactionsPage />);

    expect(await screen.findByText("No transactions")).toBeInTheDocument();
  });
});
