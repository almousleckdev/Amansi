import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { VendorOrder } from "./vendor-order";

const speech = vi.hoisted(() => ({ speakFrench: vi.fn(async () => undefined), stopSpeaking: vi.fn() }));
const chime = vi.hoisted(() => vi.fn());

vi.mock("@/lib/audio/speak-french", () => speech);
vi.mock("./play-new-order-chime", () => ({ NEW_ORDER_CHIME_MS: 1_000, playNewOrderChime: chime }));

import { announceNewOrders } from "./announce-new-orders";

const orderFrom = (name: string | null) => ({ customer: { name, avatarUrl: null } }) as VendorOrder;

describe("announceNewOrders", () => {
  let waiting: VendorOrder[];
  let stop: AbortController;

  beforeEach(() => {
    vi.useFakeTimers();
    vi.clearAllMocks();
    waiting = [orderFrom("Awa Traoré")];
    stop = new AbortController();
  });

  afterEach(() => {
    stop.abort();
    vi.useRealTimers();
  });

  it("rings, then says who ordered, in French", async () => {
    void announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(1_000);

    expect(chime).toHaveBeenCalledTimes(1);
    expect(speech.speakFrench).toHaveBeenCalledWith("Vous avez une nouvelle commande d’Awa Traoré.");
  });

  it("keeps ringing for as long as the order waits", async () => {
    void announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(60_000);

    expect(speech.speakFrench.mock.calls.length).toBeGreaterThan(10);
  });

  it("goes quiet once every order is answered", async () => {
    const done = announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(1_000);
    waiting = [];
    await vi.advanceTimersByTimeAsync(10_000);
    await done;

    expect(chime).toHaveBeenCalledTimes(1);
  });

  it("stops at once, in the middle of a sentence, when it is told to", async () => {
    void announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(1_000);
    stop.abort();
    await vi.advanceTimersByTimeAsync(10_000);

    expect(speech.stopSpeaking).toHaveBeenCalled();
    expect(chime).toHaveBeenCalledTimes(1);
  });

  it("announces several waiting orders in turn", async () => {
    waiting = [orderFrom("Awa"), orderFrom("Moussa")];
    void announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(5_000);

    expect(speech.speakFrench.mock.calls.flat()).toEqual(["Vous avez une nouvelle commande d’Awa.", "Vous avez une nouvelle commande de Moussa."]);
  });

  it("does not invent a name when the customer has none", async () => {
    waiting = [orderFrom(null)];
    void announceNewOrders(() => waiting, stop.signal);
    await vi.advanceTimersByTimeAsync(1_000);

    expect(speech.speakFrench).toHaveBeenCalledWith("Vous avez une nouvelle commande.");
  });
});
