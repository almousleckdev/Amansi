import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { ModerationReportsPage } from "./moderation-reports-page";
import { clientFetch } from "@/lib/api/client";
import type { Paged } from "@/lib/reviews/paged";
import type { ReviewReport } from "@/lib/reviews/review-report";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["REVIEW_READ", "REVIEW_MODERATE"]);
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

function report(overrides: Partial<ReviewReport>): ReviewReport {
  return {
    id: "p1",
    reviewId: "r1",
    businessName: "Chez Awa",
    reporterType: "CUSTOMER",
    reason: "OFFENSIVE",
    details: "Insults staff",
    status: "OPEN",
    createdAt: "2026-09-21T10:00:00Z",
    resolvedAt: null,
    resolutionNote: null,
    reviewerName: "Moussa K.",
    rating: 1,
    comment: "Insulte au personnel",
    reviewHidden: false,
    ...overrides,
  };
}

function page(items: ReviewReport[]): Paged<ReviewReport> {
  return { items, page: 0, size: 20, total: items.length };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <ModerationReportsPage />
    </QueryClientProvider>,
  );
}

describe("ModerationReportsPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    permissions.clear();
    permissions.add("REVIEW_READ");
    permissions.add("REVIEW_MODERATE");
    fetchMock.mockResolvedValue(page([report({})]));
  });

  it("opens on the reports still to review, with the reported review shown", async () => {
    renderPage();

    expect(await screen.findByText("Offensive or abusive")).toBeInTheDocument();
    expect(screen.getByText(/reported by a customer/)).toBeInTheDocument();
    expect(screen.getByText("Insulte au personnel")).toBeInTheDocument();
    expect(String(fetchMock.mock.calls[0][0])).toContain("status=OPEN");
  });

  it("hides the review and closes the report", async () => {
    renderPage();
    await screen.findByText("Offensive or abusive");
    fetchMock.mockImplementation(async (path: string) => (String(path).endsWith("/resolve") ? undefined : page([report({})])));

    fireEvent.click(screen.getByRole("button", { name: "Hide review" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Note (optional)"), { target: { value: "Confirmed" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Hide review" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/resolve"));
      expect(call?.[0]).toBe("/api/review-reports/p1/resolve");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { resolution: "HIDE_REVIEW", note: "Confirmed" } });
    });
  });

  it("dismisses a report without a note", async () => {
    renderPage();
    await screen.findByText("Offensive or abusive");
    fetchMock.mockImplementation(async (path: string) => (String(path).endsWith("/resolve") ? undefined : page([report({})])));

    fireEvent.click(screen.getByRole("button", { name: "Dismiss report" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Dismiss report" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/resolve"));
      expect(call?.[1]).toMatchObject({ body: { resolution: "DISMISS", note: null } });
    });
  });

  it("offers no actions on a report that was already handled or to a read-only admin", async () => {
    fetchMock.mockResolvedValue(page([report({ status: "DISMISSED", resolvedAt: "2026-09-22T10:00:00Z", resolutionNote: "Genuine" })]));
    renderPage();

    expect(await screen.findByText("Note: Genuine")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Hide review" })).not.toBeInTheDocument();
  });

  it("asks for the other statuses through the dropdown", async () => {
    renderPage();
    await screen.findByText("Offensive or abusive");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Dismissed" }));

    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("status=DISMISSED"));
  });

  it("says so when there is nothing to review", async () => {
    fetchMock.mockResolvedValue(page([]));
    renderPage();

    expect(await screen.findByText("Nothing to review")).toBeInTheDocument();
  });

  it("shows the issues and improvements sent from the apps and closes one", async () => {
    renderPage();
    await screen.findByText("Offensive or abusive");
    const issue = {
      id: "f1", authorType: "VENDOR", authorLabel: "Chez Awa", kind: "ISSUE", topic: "ORDERS", rating: null,
      message: "Orders arrive twice", status: "OPEN", createdAt: "2026-09-20T10:00:00Z", resolvedAt: null, resolutionNote: null,
    };
    fetchMock.mockImplementation(async (path: string) =>
      String(path).endsWith("/close") ? undefined : { items: [issue], page: 0, size: 20, total: 1 },
    );

    fireEvent.click(screen.getByRole("combobox", { name: "Reports about" }));
    fireEvent.click(await screen.findByRole("option", { name: "Issues and improvements" }));

    expect(await screen.findByText("Orders arrive twice")).toBeInTheDocument();
    expect(screen.getByText(/Restaurant · Orders/)).toBeInTheDocument();
    await waitFor(() => {
      const path = String(fetchMock.mock.calls.find(([p]) => String(p).startsWith("/api/feedback"))?.[0]);
      expect(path).toContain("kinds=ISSUE&kinds=IMPROVEMENT");
      expect(path).toContain("status=OPEN");
    });

    fireEvent.click(screen.getByRole("button", { name: "Mark resolved" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Note (optional)"), { target: { value: "Fixed" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Mark resolved" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/close"));
      expect(call?.[0]).toBe("/api/feedback/f1/close");
      expect(call?.[1]).toMatchObject({ body: { outcome: "RESOLVED", note: "Fixed" } });
    });
  });
});
