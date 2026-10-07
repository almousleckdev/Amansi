import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { VendorApplications } from "./vendor-applications";
import { clientFetch } from "@/lib/api/client";
import type { VendorApplicationSummary } from "@/lib/vendors/vendor-application-summary";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("./vendor-detail-sheet", () => ({ VendorDetailSheet: () => null }));

const fetchMock = vi.mocked(clientFetch);

function vendor(overrides: Partial<VendorApplicationSummary>): VendorApplicationSummary {
  return {
    id: "v",
    displayName: "Chez Awa",
    legalName: "Awa Traoré SARL",
    businessType: "RESTAURANT",
    status: "PENDING_REVIEW",
    submittedAt: "2026-09-10T09:00:00Z",
    ...overrides,
  } as VendorApplicationSummary;
}

const ITEMS = [
  vendor({ id: "1" }),
  vendor({ id: "2", displayName: "Bakery Kone", legalName: "Kone & Fils", businessType: "BAKERY_PATISSERIE", submittedAt: "2026-08-01T09:00:00Z" }),
  vendor({ id: "3", displayName: "Café Ségou", legalName: "Ségou Café", businessType: "COFFEE_SHOP", status: "ACTIVE" }),
];

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <VendorApplications />
    </QueryClientProvider>,
  );
}

describe("VendorApplications filtering", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    fetchMock.mockResolvedValue(ITEMS);
  });

  it("opens on pending applications, with status as a dropdown rather than tabs", async () => {
    renderPage();

    expect(await screen.findByText("Chez Awa")).toBeInTheDocument();
    expect(screen.queryByText("Café Ségou")).not.toBeInTheDocument();
    expect(screen.queryByRole("tab")).not.toBeInTheDocument();
    expect(screen.getByRole("combobox", { name: "Status" })).toHaveTextContent("Pending review");
    expect(screen.getByText("2 of 3 vendors")).toBeInTheDocument();
  });

  it("narrows by search and offers to clear it", async () => {
    renderPage();
    await screen.findByText("Chez Awa");

    fireEvent.change(screen.getByLabelText("Search vendors"), { target: { value: "kone" } });

    expect(screen.getByText("Bakery Kone")).toBeInTheDocument();
    expect(screen.queryByText("Chez Awa")).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /^Clear (filter|\d+ filters)$/ }));

    expect(await screen.findByText("Chez Awa")).toBeInTheDocument();
  });

  it("narrows by the date the application was submitted", async () => {
    renderPage();
    await screen.findByText("Chez Awa");

    fireEvent.change(screen.getByLabelText("Submitted from"), { target: { value: "2026-09-01" } });

    expect(screen.getByText("Chez Awa")).toBeInTheDocument();
    expect(screen.queryByText("Bakery Kone")).not.toBeInTheDocument();
  });

  it("says so when nothing matches", async () => {
    renderPage();
    await screen.findByText("Chez Awa");

    fireEvent.change(screen.getByLabelText("Search vendors"), { target: { value: "zzz" } });

    await waitFor(() => expect(screen.getByText("No vendors found")).toBeInTheDocument());
  });
});
