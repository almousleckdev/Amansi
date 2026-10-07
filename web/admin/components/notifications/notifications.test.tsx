import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { NotificationsPage } from "@/components/notifications/notifications-page";
import { clientFetch } from "@/lib/api/client";
import type { AdminNotification } from "@/lib/notifications/admin-notification";
import type { NotificationPage } from "@/lib/notifications/notification-page";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("next/link", () => ({
  default: ({ href, children, onClick }: { href: string; children: React.ReactNode; onClick?: () => void }) => (
    <a
      href={href}
      onClick={(event) => {
        event.preventDefault();
        onClick?.();
      }}
    >
      {children}
    </a>
  ),
}));

const fetchMock = vi.mocked(clientFetch);

const locked: AdminNotification = {
  id: "n1",
  type: "DELIVERY_CODE_LOCKED",
  createdAt: "2026-10-07T15:00:00Z",
  read: false,
  params: {
    orderReference: "AMS-LOCK0001",
    failedAttempts: "3",
    driverName: "Ibrahim Diarra",
    driverPhone: "+22370000001",
    customerName: "Moussa",
    customerPhone: "+22370000200",
    vendorName: "Chez Awa",
    vendorPhone: "+22370000100",
    vendorAddress: "Hamdallaye",
    dropoffAddress: "ACI 2000",
  },
};

function page(items: AdminNotification[]): NotificationPage {
  return { items, page: 0, size: 20, total: items.length };
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={client}>
      <NotificationsPage />
    </QueryClientProvider>,
  );
}

describe("NotificationsPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
  });

  it("shows who to contact when a delivery code is locked", async () => {
    fetchMock.mockResolvedValue(page([locked]));
    renderPage();

    expect(await screen.findByText("Delivery code locked · AMS-LOCK0001")).toBeInTheDocument();
    expect(screen.getByText("Ibrahim Diarra")).toBeInTheDocument();
    expect(screen.getByText("Moussa")).toBeInTheDocument();
    expect(screen.getByText("Chez Awa")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "+22370000200" })).toHaveAttribute("href", "tel:+22370000200");
    expect(screen.getByText("ACI 2000")).toBeInTheDocument();
  });

  it("marks a notification as read when its delivery is opened", async () => {
    fetchMock.mockResolvedValue(page([locked]));
    renderPage();

    fireEvent.click(await screen.findByRole("link", { name: "Open deliveries" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/notifications/n1/read", { method: "POST" }));
  });

  it("says everything is handled when there is nothing to show", async () => {
    fetchMock.mockResolvedValue(page([]));
    renderPage();

    expect(await screen.findByText("You're all caught up")).toBeInTheDocument();
  });
});
