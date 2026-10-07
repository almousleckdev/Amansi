import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { NotificationsPage } from "./notifications-page";
import { clientFetch } from "@/lib/api/client";
import type { NotificationPage } from "@/lib/notifications/notification-page";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("next/link", () => ({
  default: ({ href, children, onClick, className }: { href: string; children: React.ReactNode; onClick?: () => void; className?: string }) => (
    <a href={href} onClick={(event) => { event.preventDefault(); onClick?.(); }} className={className}>
      {children}
    </a>
  ),
}));

const fetchMock = vi.mocked(clientFetch);

const page: NotificationPage = {
  items: [
    { id: "n1", type: "NEW_ORDER", params: { orderReference: "AMS-1" }, createdAt: "2026-10-06T10:00:00Z", read: false },
    { id: "n2", type: "REVIEW_RECEIVED", params: { rating: "5" }, createdAt: "2026-10-05T10:00:00Z", read: true },
  ],
  page: 0,
  size: 20,
  total: 2,
};

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <NotificationsPage />
    </QueryClientProvider>,
  );
}

describe("NotificationsPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    fetchMock.mockImplementation(async (path: string) => (String(path).startsWith("/api/notifications?") ? page : undefined));
  });

  it("lists the notifications and marks the unread one", async () => {
    renderPage();

    expect(await screen.findByText("New order")).toBeInTheDocument();
    expect(screen.getByText(/Order AMS-1 was paid/)).toBeInTheDocument();
    expect(screen.getByText("New review")).toBeInTheDocument();
    expect(screen.getAllByRole("img", { name: "Unread" })).toHaveLength(1);
  });

  it("marks a notification as read when it is opened", async () => {
    renderPage();

    fireEvent.click(await screen.findByText("New order"));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/notifications/n1/read", { method: "POST" }),
    );
  });

  it("does not call the API again for one that was already read", async () => {
    renderPage();

    fireEvent.click(await screen.findByText("New review"));

    expect(fetchMock.mock.calls.some(([path]) => String(path).endsWith("/read"))).toBe(false);
  });

  it("marks everything as read", async () => {
    renderPage();
    await screen.findByText("New order");

    fireEvent.click(screen.getByRole("button", { name: /Mark all as read/ }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/notifications/read-all", { method: "POST" }));
  });

  it("says so when there is nothing yet and cannot mark anything", async () => {
    fetchMock.mockResolvedValue({ items: [], page: 0, size: 20, total: 0 });
    renderPage();

    expect(await screen.findByText("No notification yet")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /Mark all as read/ })).toBeDisabled();
  });
});
