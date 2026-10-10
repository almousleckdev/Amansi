import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import type { PushMessage } from "@/lib/push/push-message";
import type { PushPermissionState } from "@/lib/push/push-permission-state";

const readPushPermission = vi.fn();
const enablePush = vi.fn();
const restorePush = vi.fn();
const push = vi.fn();
const toast = vi.fn();
const toastError = vi.fn();
let deliver: (message: PushMessage) => void = () => undefined;

vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));
vi.mock("sonner", () => ({ toast: Object.assign((...args: unknown[]) => toast(...args), { error: (...args: unknown[]) => toastError(...args) }) }));
vi.mock("@/lib/push/read-push-permission", () => ({ readPushPermission: () => readPushPermission() }));
vi.mock("@/lib/push/web-push", () => ({
  enablePush: () => enablePush(),
  restorePush: () => restorePush(),
}));
vi.mock("@/lib/push/subscribe-to-push-messages", () => ({
  subscribeToPushMessages: (handler: (message: PushMessage) => void) => {
    deliver = handler;
    return () => undefined;
  },
}));

import { PushManager } from "./push-manager";

const MESSAGE: PushMessage = {
  title: "No rider found",
  body: "A delivery found no rider and needs your attention.",
  path: "/delivery/live",
  type: "DISPATCH_FAILED",
  notificationId: "n-1",
};

function renderManager() {
  const client = new QueryClient();
  const invalidate = vi.spyOn(client, "invalidateQueries");
  render(
    <QueryClientProvider client={client}>
      <PushManager />
    </QueryClientProvider>,
  );
  return invalidate;
}

function permission(state: PushPermissionState) {
  readPushPermission.mockResolvedValue(state);
}

describe("PushManager", () => {
  beforeEach(() => {
    [readPushPermission, enablePush, restorePush, push, toast, toastError].forEach((mock) => mock.mockReset());
    restorePush.mockResolvedValue(undefined);
    window.sessionStorage.clear();
    vi.spyOn(document, "hasFocus").mockReturnValue(true);
  });

  it("offers to turn on alerts while the browser has not been asked yet", async () => {
    permission("default");

    renderManager();

    expect(await screen.findByRole("button", { name: "Turn on alerts" })).toBeInTheDocument();
  });

  it.each<PushPermissionState>(["denied", "unsupported", "unconfigured"])("shows nothing when push is %s", async (state) => {
    permission(state);

    renderManager();

    await waitFor(() => expect(readPushPermission).toHaveBeenCalled());
    expect(screen.queryByRole("button", { name: "Turn on alerts" })).toBeNull();
  });

  it("turning on alerts asks the browser and then hides the offer", async () => {
    permission("default");
    enablePush.mockResolvedValue("granted");
    renderManager();

    fireEvent.click(await screen.findByRole("button", { name: "Turn on alerts" }));

    await waitFor(() => expect(screen.queryByRole("button", { name: "Turn on alerts" })).toBeNull());
    expect(enablePush).toHaveBeenCalledTimes(1);
  });

  it("says so when turning on alerts fails and keeps the offer", async () => {
    permission("default");
    enablePush.mockRejectedValue(new Error("boom"));
    renderManager();

    fireEvent.click(await screen.findByRole("button", { name: "Turn on alerts" }));

    await waitFor(() => expect(toastError).toHaveBeenCalledWith("Could not turn on alerts. Please try again."));
    expect(screen.getByRole("button", { name: "Turn on alerts" })).toBeInTheDocument();
  });

  it("'Not now' hides the offer for the rest of the visit", async () => {
    permission("default");
    renderManager();

    fireEvent.click(await screen.findByRole("button", { name: "Not now" }));

    expect(screen.queryByRole("button", { name: "Turn on alerts" })).toBeNull();
    expect(enablePush).not.toHaveBeenCalled();
  });

  it("does not offer again in the same visit after 'Not now'", async () => {
    window.sessionStorage.setItem("amansi.push.prompt.dismissed", "1");
    permission("default");

    renderManager();

    await waitFor(() => expect(readPushPermission).toHaveBeenCalled());
    expect(screen.queryByRole("button", { name: "Turn on alerts" })).toBeNull();
  });

  it("registers the browser again on every visit once it was allowed", async () => {
    permission("granted");

    renderManager();

    await waitFor(() => expect(restorePush).toHaveBeenCalledTimes(1));
  });

  it("a push while the panel is open refreshes the deliveries and notifications and shows a toast that opens the page", async () => {
    permission("granted");
    const invalidate = renderManager();
    await waitFor(() => expect(restorePush).toHaveBeenCalled());

    act(() => deliver(MESSAGE));

    expect(invalidate).toHaveBeenCalledWith({ queryKey: ["deliveries"] });
    expect(invalidate).toHaveBeenCalledWith({ queryKey: ["admin-notifications"] });
    expect(toast).toHaveBeenCalledTimes(1);
    expect(toast.mock.calls[0][0]).toBe("No rider found");
    toast.mock.calls[0][1].action.onClick();
    expect(push).toHaveBeenCalledWith("/delivery/live");
  });

  it("refreshes the data without a toast when the tab is in the background", async () => {
    permission("granted");
    vi.spyOn(document, "hasFocus").mockReturnValue(false);
    const invalidate = renderManager();
    await waitFor(() => expect(restorePush).toHaveBeenCalled());

    act(() => deliver(MESSAGE));

    expect(invalidate).toHaveBeenCalledWith({ queryKey: ["deliveries"] });
    expect(toast).not.toHaveBeenCalled();
  });
});
