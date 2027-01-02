import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { ReviewsPage } from "./reviews-page";
import { clientFetch } from "@/lib/api/client";
import type { VendorReview } from "@/lib/reviews/vendor-review";
import type { VendorReviewList } from "@/lib/reviews/vendor-review-list";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["REVIEW_READ", "REVIEW_RESPOND"]);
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

function review(overrides: Partial<VendorReview>): VendorReview {
  return {
    id: "r1",
    reviewerName: "Awa T.",
    reviewerAvatarUrl: null,
    locationName: "Awa Hamdallaye",
    rating: 5,
    kind: "DELIVERY",
    marks: null,
    comment: "Délicieux",
    createdAt: "2026-09-20T10:00:00Z",
    hidden: false,
    reply: null,
    reportedByYou: false,
    ...overrides,
  };
}

function list(items: VendorReview[]): VendorReviewList {
  return {
    summary: { average: 3, count: 2, distribution: { "5": 1, "1": 1 } },
    reviews: { items, page: 0, size: 10, total: items.length },
  };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <ReviewsPage />
    </QueryClientProvider>,
  );
}

describe("ReviewsPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    permissions.clear();
    permissions.add("REVIEW_READ");
    permissions.add("REVIEW_RESPOND");
    fetchMock.mockResolvedValue(
      list([
        review({}),
        review({ id: "r2", reviewerName: "Moussa K.", rating: 1, comment: "Trop long", reply: { body: "Désolé", repliedAt: "2026-09-21T10:00:00Z" } }),
      ]),
    );
  });

  it("shows where the customer ate and the marks given for a visit", async () => {
    fetchMock.mockResolvedValue(list([review({ kind: "ON_SITE", rating: 4, marks: { food: 5, service: 2, atmosphere: null } })]));
    renderPage();

    expect(await screen.findByText(/On site, Awa Hamdallaye/)).toBeInTheDocument();
    expect(screen.getByText("Service")).toBeInTheDocument();
    expect(screen.getByLabelText("2 out of 5 stars")).toBeInTheDocument();
    expect(screen.queryByText("Atmosphere")).not.toBeInTheDocument();
  });

  it("shows the average, the distribution and each review with its reply", async () => {
    renderPage();

    expect(await screen.findByText("Délicieux")).toBeInTheDocument();
    expect(screen.getByText("3,0")).toBeInTheDocument();
    expect(screen.getAllByText("2 reviews").length).toBeGreaterThan(0);
    expect(screen.getByText("Désolé")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Reply" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Edit reply" })).toBeInTheDocument();
  });

  it("asks the API for the rating and the reply status that were chosen", async () => {
    renderPage();
    await screen.findByText("Délicieux");

    fireEvent.click(screen.getByRole("combobox", { name: "Rating" }));
    fireEvent.click(await screen.findByRole("option", { name: "1 star" }));
    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("rating=1"));

    fireEvent.click(screen.getByRole("combobox", { name: "Reply" }));
    fireEvent.click(await screen.findByRole("option", { name: "Waiting for a reply" }));
    await waitFor(() => expect(String(fetchMock.mock.calls.at(-1)?.[0])).toContain("answered=false"));
  });

  it("publishes a reply and refreshes the list", async () => {
    renderPage();
    await screen.findByText("Délicieux");
    fetchMock.mockImplementation(async (path: string) =>
      String(path).includes("/reply") ? { body: "Merci Awa", repliedAt: "2026-09-22T10:00:00Z" } : list([review({})]),
    );

    fireEvent.click(screen.getByRole("button", { name: "Reply" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByRole("button", { name: "Publish reply" })).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText("Your reply"), { target: { value: "  Merci Awa  " } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Publish reply" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/reply"));
      expect(call?.[0]).toBe("/api/reviews/r1/reply");
      expect(call?.[1]).toMatchObject({ method: "PUT", body: { body: "Merci Awa" } });
    });
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("reports a review with a reason", async () => {
    renderPage();
    await screen.findByText("Délicieux");
    fetchMock.mockImplementation(async (path: string) => (String(path).includes("/report") ? undefined : list([review({})])));

    fireEvent.click(screen.getAllByRole("button", { name: "Report" })[0]);
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByRole("button", { name: "Send report" })).toBeDisabled();
    fireEvent.click(within(dialog).getByRole("combobox"));
    fireEvent.click(await screen.findByRole("option", { name: "Not a real customer" }));
    fireEvent.click(within(dialog).getByRole("button", { name: "Send report" }));

    await waitFor(() => {
      const call = fetchMock.mock.calls.find(([path]) => String(path).endsWith("/report"));
      expect(call?.[0]).toBe("/api/reviews/r1/report");
      expect(call?.[1]).toMatchObject({ method: "POST", body: { reason: "FAKE", details: null } });
    });
  });

  it("shows what was already reported and what an admin removed, without reply buttons", async () => {
    fetchMock.mockResolvedValue(
      list([review({ reportedByYou: true }), review({ id: "r3", hidden: true, reviewerName: "Kadi S." })]),
    );
    renderPage();

    expect(await screen.findByText("Removed by Naddina")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Reported" })).toBeDisabled();
    expect(screen.getAllByRole("button", { name: "Reply" })).toHaveLength(1);
  });

  it("lets staff read the reviews but not answer or report them", async () => {
    permissions.delete("REVIEW_RESPOND");
    renderPage();
    await screen.findByText("Délicieux");

    expect(screen.queryByRole("button", { name: "Reply" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Report" })).not.toBeInTheDocument();
  });

  it("says so when there is no review", async () => {
    fetchMock.mockResolvedValue({ summary: { average: 0, count: 0, distribution: {} }, reviews: { items: [], page: 0, size: 10, total: 0 } });
    renderPage();

    expect(await screen.findByText("No review yet")).toBeInTheDocument();
  });
});
