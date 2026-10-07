import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { SupportPage } from "./support-page";
import { clientFetch } from "@/lib/api/client";
import type { SupportPage as Page } from "@/lib/support/support-page";
import type { SupportRequest } from "@/lib/support/support-request";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["SUPPORT_READ", "SUPPORT_MANAGE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const fetchMock = vi.mocked(clientFetch);

const request: SupportRequest = {
  id: "s1",
  driverId: "d1",
  category: "LOST_ORDER",
  deliveryId: null,
  message: "The bag was empty",
  status: "OPEN",
  createdAt: "2026-10-06T10:00:00Z",
  resolvedAt: null,
  resolvedBy: null,
};

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <SupportPage />
    </QueryClientProvider>,
  );
}

describe("SupportPage", () => {
  beforeEach(() => {
    fetchMock.mockReset();
    permissions.add("SUPPORT_MANAGE");
    fetchMock.mockImplementation(async (path: string) => {
      const url = String(path);
      if (url.startsWith("/api/drivers")) return [{ id: "d1", phoneNumber: "+22370000001", fullName: "Ibrahim Diarra", status: "APPROVED" }];
      if (url.startsWith("/api/driver-support-requests?")) return { items: [request], page: 0, size: 20, total: 1 } satisfies Page;
      return request;
    });
  });

  it("opens on the requests still to handle, with the rider's name", async () => {
    renderPage();

    expect(await screen.findByText("The bag was empty")).toBeInTheDocument();
    expect(await screen.findByText("Ibrahim Diarra")).toBeInTheDocument();
    expect(screen.getByText("Lost order")).toBeInTheDocument();
    expect(String(fetchMock.mock.calls.find(([p]) => String(p).startsWith("/api/driver-support-requests?"))?.[0])).toContain("status=OPEN");
  });

  it("resolves a request", async () => {
    renderPage();

    fireEvent.click(await screen.findByRole("button", { name: "Mark resolved" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/driver-support-requests/s1/resolve", { method: "POST" }));
  });

  it("looks at the other statuses through the dropdown", async () => {
    renderPage();
    await screen.findByText("The bag was empty");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Resolved" }));

    await waitFor(() => {
      const path = String(fetchMock.mock.calls.filter(([p]) => String(p).startsWith("/api/driver-support-requests?")).at(-1)?.[0]);
      expect(path).toContain("status=RESOLVED");
    });
  });

  it("cannot resolve without the manage permission", async () => {
    permissions.delete("SUPPORT_MANAGE");
    renderPage();
    await screen.findByText("The bag was empty");

    expect(screen.queryByRole("button", { name: "Mark resolved" })).not.toBeInTheDocument();
  });
});
