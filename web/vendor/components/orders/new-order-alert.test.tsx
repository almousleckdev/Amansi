import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { act, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ORDERS_KEY } from "@/lib/orders/queries";

const state = vi.hoisted(() => ({ canRead: true, soundAllowed: true, signals: [] as AbortSignal[] }));
const fetchOrders = vi.hoisted(() => vi.fn());
const allowSound = vi.hoisted(() => vi.fn());
const announce = vi.hoisted(() => vi.fn());

vi.mock("@/components/providers/auth-provider", () => ({ useAuth: () => ({ can: () => state.canRead }) }));
vi.mock("@/lib/orders/queries", async (original) => ({ ...(await original<object>()), fetchOrders }));
vi.mock("@/lib/audio/use-sound-allowed", () => ({ allowSound, useSoundAllowed: () => state.soundAllowed }));
vi.mock("@/lib/orders/announce-new-orders", () => ({ announceNewOrders: announce }));

import { NewOrderAlert } from "./new-order-alert";

const pageOf = (...names: string[]) => ({
  items: names.map((name, index) => ({ id: `o-${index}`, customer: { name, avatarUrl: null } })),
  page: 0,
  size: 10,
  total: names.length,
});

function mount() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <NewOrderAlert />
    </QueryClientProvider>,
  );
  return client;
}

describe("NewOrderAlert", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    Object.assign(state, { canRead: true, soundAllowed: true, signals: [] });
    announce.mockImplementation((_waiting: unknown, signal: AbortSignal) => {
      state.signals.push(signal);
      return new Promise<void>((resolve) => signal.addEventListener("abort", () => resolve()));
    });
    fetchOrders.mockResolvedValue(pageOf("Awa"));
  });

  it("rings and shows who ordered while an order waits for an answer", async () => {
    mount();

    expect(await screen.findByRole("alert")).toHaveTextContent("New order from Awa");
    expect(screen.getByRole("link", { name: "Accept or reject" })).toHaveAttribute("href", "/orders");
    await waitFor(() => expect(announce).toHaveBeenCalledTimes(1));
    expect(fetchOrders).toHaveBeenCalledWith(expect.objectContaining({ statuses: ["PLACED"] }));
  });

  it("stops ringing and disappears once the order is accepted or rejected", async () => {
    const client = mount();
    await waitFor(() => expect(announce).toHaveBeenCalledTimes(1));

    fetchOrders.mockResolvedValue(pageOf());
    await act(() => client.invalidateQueries({ queryKey: ORDERS_KEY }));

    await waitFor(() => expect(screen.queryByRole("alert")).toBeNull());
    expect(state.signals[0].aborted).toBe(true);
  });

  it("does not restart the sentence when a second order arrives", async () => {
    const client = mount();
    await waitFor(() => expect(announce).toHaveBeenCalledTimes(1));

    fetchOrders.mockResolvedValue(pageOf("Awa", "Moussa"));
    await act(() => client.invalidateQueries({ queryKey: ORDERS_KEY }));

    await waitFor(() => expect(screen.getByRole("alert")).toHaveTextContent("2 new orders are waiting"));
    expect(announce).toHaveBeenCalledTimes(1);
  });

  it("counts every waiting order, not only the ones it announces", async () => {
    fetchOrders.mockResolvedValue({ ...pageOf("Awa", "Moussa"), total: 14 });
    mount();

    expect(await screen.findByRole("alert")).toHaveTextContent("14 new orders are waiting");
  });

  it("asks for a click when the browser blocks sound", async () => {
    state.soundAllowed = false;
    mount();

    await userEvent.click(await screen.findByRole("button", { name: "Enable sound" }));

    expect(allowSound).toHaveBeenCalled();
    expect(announce).not.toHaveBeenCalled();
  });

  it("does nothing for staff who cannot read orders", () => {
    state.canRead = false;
    mount();

    expect(fetchOrders).not.toHaveBeenCalled();
    expect(screen.queryByRole("alert")).toBeNull();
  });
});
