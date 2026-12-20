import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { beforeEach, describe, expect, it, vi } from "vitest";

type Listener = (event: Record<string, unknown>) => void;

const SOURCE = readFileSync(fileURLToPath(new URL("./firebase-messaging-sw.js", import.meta.url)), "utf8");

function load(clients: Array<Record<string, unknown>>) {
  const listeners: Record<string, Listener> = {};
  const showNotification = vi.fn().mockResolvedValue(undefined);
  const openWindow = vi.fn().mockResolvedValue(undefined);
  const worker = {
    addEventListener: (type: string, listener: Listener) => {
      listeners[type] = listener;
    },
    registration: { showNotification },
    clients: { matchAll: vi.fn().mockResolvedValue(clients), openWindow, claim: vi.fn(), },
    location: { origin: "https://admin.example" },
    skipWaiting: vi.fn(),
  };
  new Function("self", SOURCE)(worker);
  return { listeners, showNotification, openWindow };
}

async function push(listeners: Record<string, Listener>, data: unknown) {
  const waits: Promise<unknown>[] = [];
  listeners.push({ data: { json: () => data }, waitUntil: (promise: Promise<unknown>) => waits.push(promise) });
  await Promise.all(waits);
}

function client(overrides: Record<string, unknown> = {}) {
  return {
    focused: false,
    url: "https://admin.example/deliveries",
    postMessage: vi.fn(),
    focus: vi.fn().mockResolvedValue(undefined),
    navigate: vi.fn().mockResolvedValue(undefined),
    ...overrides,
  };
}

const PAYLOAD = {
  data: { title: "No rider found", body: "A delivery found no rider and needs your attention.", path: "/delivery/live", notificationId: "n-1" },
};

describe("push service worker", () => {
  let current: ReturnType<typeof client>;

  beforeEach(() => {
    current = client();
  });

  it("shows a system notification when no tab of the panel is in front", async () => {
    const { listeners, showNotification } = load([current]);

    await push(listeners, PAYLOAD);

    expect(showNotification).toHaveBeenCalledWith("No rider found", {
      body: "A delivery found no rider and needs your attention.",
      icon: "/logo/icon.png",
      tag: "n-1",
      data: { path: "/delivery/live" },
    });
  });

  it("only forwards the push to a tab the user is looking at", async () => {
    const focused = client({ focused: true });
    const { listeners, showNotification } = load([focused]);

    await push(listeners, PAYLOAD);

    expect(showNotification).not.toHaveBeenCalled();
    expect(focused.postMessage).toHaveBeenCalledWith({ source: "amansi-push", data: PAYLOAD.data });
  });

  it("also tells open background tabs so they refresh their data", async () => {
    const { listeners } = load([current]);

    await push(listeners, PAYLOAD);

    expect(current.postMessage).toHaveBeenCalledTimes(1);
  });

  it("shows a notification even when the panel is not open at all", async () => {
    const { listeners, showNotification } = load([]);

    await push(listeners, PAYLOAD);

    expect(showNotification).toHaveBeenCalledTimes(1);
  });

  it("survives a push without a readable payload", async () => {
    const { listeners, showNotification } = load([]);
    const waits: Promise<unknown>[] = [];
    listeners.push({
      data: { json: () => { throw new Error("not json"); } },
      waitUntil: (promise: Promise<unknown>) => waits.push(promise),
    });
    await Promise.all(waits);

    expect(showNotification.mock.calls[0][0]).toBe("Naddina");
  });

  it("never lets a push send the tab to another site", async () => {
    const { listeners, showNotification } = load([]);

    await push(listeners, { data: { title: "t", path: "https://evil.example/x" } });

    expect(showNotification.mock.calls[0][1].data).toEqual({ path: "/" });
  });

  it("clicking brings the open panel tab forward on the right page", async () => {
    const { listeners } = load([current]);
    const waits: Promise<unknown>[] = [];
    const close = vi.fn();

    listeners.notificationclick({
      notification: { close, data: { path: "/delivery/live" } },
      waitUntil: (promise: Promise<unknown>) => waits.push(promise),
    });
    await Promise.all(waits);

    expect(close).toHaveBeenCalled();
    expect(current.focus).toHaveBeenCalled();
    expect(current.navigate).toHaveBeenCalledWith("https://admin.example/delivery/live");
  });

  it("clicking opens the panel when no tab is open", async () => {
    const { listeners, openWindow } = load([]);
    const waits: Promise<unknown>[] = [];

    listeners.notificationclick({
      notification: { close: vi.fn(), data: { path: "/delivery/live" } },
      waitUntil: (promise: Promise<unknown>) => waits.push(promise),
    });
    await Promise.all(waits);

    expect(openWindow).toHaveBeenCalledWith("https://admin.example/delivery/live");
  });
});
