import { beforeEach, describe, expect, it, vi } from "vitest";
import { subscribeToPushMessages } from "./subscribe-to-push-messages";

describe("subscribeToPushMessages", () => {
  let listeners: Array<(event: MessageEvent) => void>;

  beforeEach(() => {
    listeners = [];
    Object.defineProperty(navigator, "serviceWorker", {
      configurable: true,
      value: {
        addEventListener: (_: string, listener: (event: MessageEvent) => void) => listeners.push(listener),
        removeEventListener: (_: string, listener: (event: MessageEvent) => void) => {
          listeners = listeners.filter((existing) => existing !== listener);
        },
      },
    });
  });

  it("hands over the pushes the worker forwards and ignores everything else", () => {
    const onMessage = vi.fn();
    subscribeToPushMessages(onMessage);

    listeners[0]({ data: { source: "amansi-push", data: { title: "New order", path: "/orders/active" } } } as MessageEvent);
    listeners[0]({ data: { source: "somebody-else", data: { title: "x" } } } as MessageEvent);

    expect(onMessage).toHaveBeenCalledTimes(1);
    expect(onMessage.mock.calls[0][0].title).toBe("New order");
  });

  it("stops listening when unsubscribed", () => {
    const stop = subscribeToPushMessages(vi.fn());

    stop();

    expect(listeners).toHaveLength(0);
  });
});
