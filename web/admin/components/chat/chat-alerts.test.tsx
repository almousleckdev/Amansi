import { act, render } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { chatEvent, chatMessage } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const sound = vi.hoisted(() => vi.fn());
const toast = vi.hoisted(() => vi.fn());
const push = vi.hoisted(() => vi.fn());

vi.mock("@/lib/chat/play-chat-sound", () => ({ playChatSound: sound }));
vi.mock("sonner", () => ({ toast }));
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

import { ChatAlerts } from "./chat-alerts";

let socket: FakeChatSocket;

function mount() {
  render(<ChatAlerts openPath="/chat" selectedParam="conversation" />, { wrapper: chatTestWrapper(socket) });
}

function incoming(overrides = {}) {
  act(() => socket.emit(chatEvent({ type: "MESSAGE", conversationId: "c-1", message: chatMessage({ sequence: 3, body: "Is it ready?", ...overrides }) })));
}

describe("ChatAlerts", () => {
  beforeEach(() => {
    sound.mockReset();
    toast.mockReset();
    push.mockReset();
    socket = new FakeChatSocket();
    vi.spyOn(document, "hasFocus").mockReturnValue(true);
    window.history.pushState({}, "", "/orders");
  });

  it("plays a sound and shows a toast for a message from the other side", () => {
    mount();

    incoming();

    expect(sound).toHaveBeenCalledTimes(1);
    expect(toast).toHaveBeenCalledWith("New message", expect.objectContaining({ description: "Is it ready?" }));
  });

  it("opens the conversation from the toast", () => {
    mount();
    incoming();

    toast.mock.calls[0][1].action.onClick();

    expect(push).toHaveBeenCalledWith("/chat?conversation=c-1");
  });

  it("says a photo was sent", () => {
    mount();

    incoming({ kind: "IMAGE", body: null });

    expect(toast).toHaveBeenCalledWith("New message", expect.objectContaining({ description: "Sent a photo" }));
  });

  it("stays quiet for my own messages", () => {
    mount();

    incoming({ mine: true });

    expect(sound).not.toHaveBeenCalled();
    expect(toast).not.toHaveBeenCalled();
  });

  it("stays quiet when that conversation is open and in view", () => {
    window.history.pushState({}, "", "/chat?conversation=c-1");
    mount();

    incoming();

    expect(sound).not.toHaveBeenCalled();
    expect(toast).not.toHaveBeenCalled();
  });

  it("still alerts for another conversation while one is open", () => {
    window.history.pushState({}, "", "/chat?conversation=c-2");
    mount();

    incoming();

    expect(sound).toHaveBeenCalledTimes(1);
  });

  it("uses a system notification instead of a toast when the tab is in the background", () => {
    vi.spyOn(document, "hasFocus").mockReturnValue(false);
    const created: Array<{ title: string; options: NotificationOptions }> = [];
    class FakeNotification {
      static permission = "granted";
      onclick: (() => void) | null = null;
      constructor(title: string, options: NotificationOptions) {
        created.push({ title, options });
      }
      close() {}
    }
    vi.stubGlobal("Notification", FakeNotification);
    mount();

    incoming();

    expect(sound).toHaveBeenCalledTimes(1);
    expect(toast).not.toHaveBeenCalled();
    expect(created).toEqual([{ title: "New message", options: { body: "Is it ready?", tag: "chat-c-1" } }]);
    vi.unstubAllGlobals();
  });
});
