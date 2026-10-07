import { render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ledger, overviewReport } from "@/lib/analytics/fixtures";
import * as queries from "@/lib/analytics/queries";
import { attentionItems } from "./admin-hero";
import { AdminDashboard } from "./admin-dashboard";

vi.mock("@/lib/analytics/queries", async () => {
  const actual = await vi.importActual<typeof import("@/lib/analytics/queries")>("@/lib/analytics/queries");
  return { ...actual, fetchOverview: vi.fn(), fetchTransactions: vi.fn() };
});
vi.mock("@/components/dashboard/latest-orders", () => ({ LatestOrders: () => <div>Latest orders list</div> }));

const granted = new Set<string>();
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ profile: { username: "almousleck" }, can: (permission: string) => granted.has(permission) }),
}));

const fetchOverview = vi.mocked(queries.fetchOverview);
const fetchTransactions = vi.mocked(queries.fetchTransactions);

function renderDashboard() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={client}>
      <AdminDashboard />
    </QueryClientProvider>,
  );
}

beforeEach(() => {
  vi.resetAllMocks();
  granted.clear();
  ["ANALYTICS_READ", "FINANCE_READ", "ORDER_READ"].forEach((permission) => granted.add(permission));
  fetchOverview.mockResolvedValue(overviewReport());
  fetchTransactions.mockResolvedValue(ledger());
});

describe("attentionItems", () => {
  it("lists nothing when nothing needs attention", () => {
    expect(attentionItems(0, 0)).toEqual([]);
    expect(attentionItems(undefined, undefined)).toEqual([]);
  });

  it("names orders waiting for a restaurant and failed refunds, with where to act", () => {
    const items = attentionItems(1, 2);

    expect(items.map((item) => [item.text, item.href])).toEqual([
      ["1 paid order is waiting for a restaurant", "/orders"],
      ["2 refunds have failed and need a retry", "/finance/refunds"],
    ]);
  });

  it("uses the singular for one failed refund", () => {
    expect(attentionItems(0, 1)[0].text).toBe("1 refund has failed and needs a retry");
  });
});

describe("AdminDashboard", () => {
  it("leads with what customers ordered today against yesterday", async () => {
    renderDashboard();

    expect(await screen.findByText(/13[\s  ]100 FCFA ordered today/)).toBeInTheDocument();
    expect(screen.getByText(/2 orders/)).toBeInTheDocument();
    expect(screen.getByText(/2 restaurants sold something this week/)).toBeInTheDocument();
  });

  it("lists what needs attention", async () => {
    renderDashboard();

    expect(await screen.findByText("5 paid orders are waiting for a restaurant")).toBeInTheDocument();
    await waitFor(() => expect(screen.getByText("2 refunds have failed and need a retry")).toBeInTheDocument());
    expect(screen.getByRole("link", { name: /waiting for a restaurant/ })).toHaveAttribute("href", "/orders");
    expect(screen.getByRole("link", { name: /refunds have failed/ })).toHaveAttribute("href", "/finance/refunds");
  });

  it("says nothing needs attention when all is well", async () => {
    fetchOverview.mockResolvedValue(overviewReport({ pipeline: { PENDING_PAYMENT: 0, PLACED: 0, ACCEPTED: 0, PREPARING: 0, READY_FOR_PICKUP: 0 } }));
    fetchTransactions.mockResolvedValue(ledger({ totals: { ...ledger().totals, refundsFailed: 0 } }));
    renderDashboard();

    expect(await screen.findByText("Nothing needs attention right now.")).toBeInTheDocument();
  });

  it("shows the weekly figures, top restaurants, the pipeline and the latest orders", async () => {
    renderDashboard();

    expect(await screen.findByText("Order value, 7 days")).toBeInTheDocument();
    expect(screen.getByText("Platform earnings, 7 days")).toBeInTheDocument();
    expect(screen.getByText("New customers, 7 days")).toBeInTheDocument();
    expect(screen.getByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByText("Orders in progress right now")).toBeInTheDocument();
    expect(screen.getByText("Latest orders list")).toBeInTheDocument();
  });

  it("asks nothing it may not read", async () => {
    granted.clear();
    renderDashboard();

    expect(await screen.findByText("The marketplace today")).toBeInTheDocument();
    expect(fetchOverview).not.toHaveBeenCalled();
    expect(fetchTransactions).not.toHaveBeenCalled();
    expect(screen.queryByText("Latest orders list")).not.toBeInTheDocument();
  });
});
