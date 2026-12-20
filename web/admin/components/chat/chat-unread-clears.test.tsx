import { act, renderHook, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { chatConversation, chatEvent, chatMessage } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchSupportThreads: vi.fn(),
  fetchConversation: vi.fn(),
  fetchChatUnread: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(),
  uploadChatImage: vi.fn(),
}));

vi.mock("@/lib/chat/chat-api", () => api);

import { useChatUnread } from "./use-chat-unread";
import { useConversationThread } from "./use-conversation-thread";
import { useSupportThreads } from "./use-support-threads";

let socket: FakeChatSocket;
let serverUnread: number;

const networkDelay = (milliseconds = 25) => new Promise((resolve) => setTimeout(resolve, milliseconds));

function openThreadAndWatchBadges() {
  return renderHook(
    () => ({
      badge: useChatUnread(),
      inbox: useSupportThreads(false),
      thread: useConversationThread("c-1"),
    }),
    { wrapper: chatTestWrapper(socket, { connected: true }) },
  );
}

describe("unread badges while a support thread is open", () => {
  beforeEach(() => {
    Object.values(api).forEach((mock) => mock.mockReset());
    socket = new FakeChatSocket();
    serverUnread = 0;
    api.fetchChatUnread.mockImplementation(async () => {
      const unread = serverUnread;
      await networkDelay();
      return { unread };
    });
    api.fetchSupportThreads.mockImplementation(async () => {
      const unread = serverUnread;
      await networkDelay();
      return { items: [chatConversation({ id: "c-1", unreadCount: unread })], page: 0, size: 20, total: 1 };
    });
    api.fetchConversation.mockResolvedValue(chatConversation({ id: "c-1" }));
    api.fetchMessages.mockResolvedValue({ items: [chatMessage({ sequence: 1 })], hasMore: false });
    api.markConversationRead.mockImplementation(async () => {
      await new Promise((resolve) => setTimeout(resolve, 10));
      serverUnread = 0;
    });
  });

  it("clears the header badge and the inbox row once the open thread is read", async () => {
    const view = openThreadAndWatchBadges();
    await waitFor(() => expect(view.result.current.thread.state.status).toBe("ready"));
    await waitFor(() => expect(view.result.current.inbox.threads).toHaveLength(1));

    serverUnread = 1;
    act(() => {
      socket.emit(
        chatEvent({
          type: "MESSAGE",
          conversationId: "c-1",
          message: chatMessage({ sequence: 2, mine: false, body: "hello" }),
        }),
      );
    });

    await waitFor(() => expect(api.markConversationRead).toHaveBeenCalledWith("c-1", 2));
    await waitFor(() => expect(view.result.current.badge).toBe(0));
    await waitFor(() => expect(api.fetchSupportThreads.mock.calls.length).toBeGreaterThanOrEqual(2));
    await waitFor(() => expect(view.result.current.inbox.isFetching).toBe(false));
    await waitFor(() => expect(view.result.current.inbox.threads[0].unreadCount).toBe(0));
  });
});
