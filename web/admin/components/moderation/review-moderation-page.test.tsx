import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { ReviewModerationPage } from "./review-moderation-page";
import { clientFetch } from "@/lib/api/client";
import type { AdminReview } from "@/lib/reviews/admin-review";
import type { Paged } from "@/lib/reviews/paged";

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

function review(overrides: Partial<AdminReview>): AdminReview {
  return {
    id: "r1",
    businessId: "b1",
    businessName: "Chez Awa",
    locationName: "Hamdallaye",
    reviewerName: "Moussa K.",
    rating: 1,
    kind: "DELIVERY",
    marks: null,
    comment: "Insulte au personnel",
    driverRating: null,
    driverComment: null,
    createdAt: "2026-09-20T10:00:00Z",
    hidden: false,
    hiddenReason: null,
    reply: null,
    openReports: 0,
    ...overrides,
  };
}

function page(items: AdminReview[]): Paged<AdminReview> {
  return { items, page: 0, size: 20, total: items.length };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <ReviewModerationPage />
    </QueryClientProvider>,
  );
}

describe("ReviewModerationPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    permissions.clear();
    permissions.add("REVIEW_READ");
    permissions.add("REVIEW_MODERATE");
    fetchMock.mockResolvedValue(page([review({ openReports: 2 }), review({ id: "r2", reviewerName: "Awa T.", rating: 5, comment: "Délicieux" })]));
  });

  it("shows where the customer ate and the marks given for a visit", async () => {
    fetchMock.mockResolvedValue(page([review({ kind: "ON_SITE", rating: 4, marks: { food: 5, service: 3, atmosphere: null } })]));
    renderPage();

    expect(await screen.findByText(/On site, Hamdallaye/)).toBeInTheDocument();
    expect(screen.getByText("Service")).toBeInTheDocument();
    expect(screen.getByLabelText("3 out of 5 stars")).toBeInTheDocument();
    expect(screen.queryByText("Atmosphere")).not.toBeInTheDocument();
  });

  it("shows each review with its restaurant, comment and open reports", async () => {
    renderPage();

    expect(await screen.findByText("Insulte au personnel")).toBeInTheDocument();
    expect(screen.getAllByText(/on Chez Awa/).length).toBe(2);
    expect(screen.getByText("2 reports")).toBeInTheDocument();
    expect(screen.getByText("2 reviews")).toBeInTheDocument();
  });

  it("sends every filter to the API", async () => {
    renderPage();
    await screen.findByText("Insulte au personnel");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Hidden" }));
    fireEvent.click(screen.getByRole("combobox", { name: "Reports" }));
    fireEvent.click(await screen.findByRole("option", { name: "With open reports" }));
    fireEvent.change(screen.getByLabelText("Written from"), { target: { value: "2026-09-01" } });

    await waitFor(() => {
      const path = String(fetchMock.mock.calls.at(-1)?.[0]);
      expect(path).toContain("visibility=HIDDEN");
      expect(path).toContain("reportedOnly=true");
      expect(path).toContain("from=2026-09-01");
    });
  });

  it("hides a review only with a reason", async () => {
    renderPage();
    await screen.findByText("Insulte au personnel");
    fetchMock.mockImplementation(async (path: string) => (String(path).endsWith("/hide") ? undefined : page([review({})])));

    fireEvent.click(screen.getAllByRole("button", { name: "Hide" })[0]);
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByRole("button", { name: "Hide review" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Reason"), { target: { value: "  Abusive language  " } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Hide review" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/hide"));
      expect(call?.[0]).toBe("/api/reviews/r1/hide");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { reason: "Abusive language" } });
    });
  });

  it("restores a hidden review with one click", async () => {
    fetchMock.mockImplementation(async (path: string) =>
      String(path).endsWith("/restore") ? undefined : page([review({ hidden: true, hiddenReason: "Abusive language" })]),
    );
    renderPage();

    expect(await screen.findByText(/Abusive language/)).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Restore" }));

    await waitFor(() => expect(fetchMock.mock.calls.some(([path]) => String(path) === "/api/reviews/r1/restore")).toBe(true));
  });

  it("shows no moderation buttons to an admin who can only read", async () => {
    permissions.delete("REVIEW_MODERATE");
    renderPage();
    await screen.findByText("Insulte au personnel");

    expect(screen.queryByRole("button", { name: "Hide" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Restore" })).not.toBeInTheDocument();
  });

  it("says so when nothing matches", async () => {
    fetchMock.mockResolvedValue(page([]));
    renderPage();

    expect(await screen.findByText("No review found")).toBeInTheDocument();
  });

  it("shows riders' ratings when the reviews are about riders", async () => {
    fetchMock.mockResolvedValue(page([review({ rating: 5, comment: "Good food", driverRating: 2, driverComment: "Late and rude" })]));
    renderPage();
    await screen.findByText("Good food");

    fireEvent.click(screen.getByRole("combobox", { name: "Reviews about" }));
    fireEvent.click(await screen.findByRole("option", { name: "Riders" }));

    expect(await screen.findByText("Late and rude")).toBeInTheDocument();
    expect(screen.getByText(/The restaurant was rated 5 out of 5/)).toBeInTheDocument();
    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("riderOnly=true"));
  });

  it("lists what people say about the platform", async () => {
    renderPage();
    await screen.findByText("Insulte au personnel");
    fetchMock.mockResolvedValue({
      items: [
        {
          id: "f1", authorType: "DRIVER", authorLabel: "Ibrahim D.", kind: "REVIEW", topic: "APP", rating: 4,
          message: "Simple to use", status: "OPEN", createdAt: "2026-09-20T10:00:00Z", resolvedAt: null, resolutionNote: null,
        },
      ],
      page: 0, size: 20, total: 1,
    });

    fireEvent.click(screen.getByRole("combobox", { name: "Reviews about" }));
    fireEvent.click(await screen.findByRole("option", { name: "The platform" }));

    expect(await screen.findByText("Simple to use")).toBeInTheDocument();
    expect(screen.getByText("Ibrahim D.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Mark resolved" })).not.toBeInTheDocument();
    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("kinds=REVIEW"));
  });
});
