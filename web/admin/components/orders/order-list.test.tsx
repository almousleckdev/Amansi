import { act, fireEvent, render, screen } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { OrderList } from "./order-list";
import { clientFetch } from "@/lib/api/client";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("./order-detail-sheet", () => ({ OrderDetailSheet: () => null }));

const fetchMock = vi.mocked(clientFetch);

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

function lastQuery(): URLSearchParams {
  const url = String(fetchMock.mock.calls.at(-1)?.[0]);
  return new URL(url, "http://admin.test").searchParams;
}

function renderList() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <OrderList />
    </QueryClientProvider>,
  );
}

describe("Admin OrderList filters", () => {
  beforeEach(() => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    fetchMock.mockReset();
    fetchMock.mockResolvedValue({ items: [], page: 0, size: 20, total: 0 });
  });

  afterEach(() => vi.useRealTimers());

  it("sends the chosen status and placed-date range to the API", async () => {
    renderList();
    await act(async () => {});

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByText("Delivered"));
    fireEvent.change(screen.getByLabelText("Placed from"), { target: { value: "2026-09-01" } });
    fireEvent.change(screen.getByLabelText("Placed to"), { target: { value: "2026-09-30" } });
    await act(async () => {});

    const query = lastQuery();
    expect(query.get("status")).toBe("DELIVERED");
    expect(query.get("from")).toBe("2026-09-01");
    expect(query.get("to")).toBe("2026-09-30");
  });

  it("waits for the typing to pause before searching", async () => {
    renderList();
    await act(async () => {});
    const callsBefore = fetchMock.mock.calls.length;

    fireEvent.change(screen.getByLabelText("Search orders"), { target: { value: "AMS-1" } });
    fireEvent.change(screen.getByLabelText("Search orders"), { target: { value: "AMS-12" } });
    await act(async () => {});
    expect(fetchMock.mock.calls.length).toBe(callsBefore);

    await act(async () => {
      vi.advanceTimersByTime(350);
    });

    expect(lastQuery().get("search")).toBe("AMS-12");
    expect(fetchMock.mock.calls.length).toBe(callsBefore + 1);
  });

  it("does not ask the API for a range that ends before it starts", async () => {
    renderList();
    await act(async () => {});

    fireEvent.change(screen.getByLabelText("Placed from"), { target: { value: "2026-09-10" } });
    fireEvent.change(screen.getByLabelText("Placed to"), { target: { value: "2026-09-01" } });
    await act(async () => {});

    expect(screen.getByText("The end date is before the start date.")).toBeInTheDocument();
    for (const [url] of fetchMock.mock.calls) {
      expect(String(url)).not.toContain("to=2026-09-01");
    }
  });
});
