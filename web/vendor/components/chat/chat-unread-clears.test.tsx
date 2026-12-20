import { act, renderHook, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { chatConversation, chatEvent, chatMessage } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchConversation: vi.fn(),
  fetchConversations: vi.fn(),
  fetchChatUnread: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(),
  uploadChatImage: vi.fn(),
}));

vi.mock("@/lib/chat/chat-api", () => api);

import { useChatUnread } from "./use-chat-unread";
import { useConversations } from "./use-conversations";
import { useConversationThread } from "./use-conversation-thread";

let socket: FakeChatSocket;
let serverUnread: number;

function openThreadAndWatchBadges() {
  return renderHook(
    () => ({
      badge: useChatUnread(),
      conversations: useConversations(),
      thread: useConversationThread("c-1"),
    }),
    { wrapper: chatTestWrapper(socket, { connected: true }) },
  );
}

describe("unread badges while a conversation is open", () => {
  beforeEach(() => {
    Object.values(api).forEach((mock) => mock.mockReset());
    socket = new FakeChatSocket();
    serverUnread = 0;
    api.fetchChatUnread.mockImplementation(async () => ({ unread: serverUnread }));
    api.fetchConversations.mockImplementation(async () => [chatConversation({ id: "c-1", unreadCount: serverUnread })]);
    api.fetchConversation.mockResolvedValue(chatConversation({ id: "c-1" }));
    api.fetchMessages.mockResolvedValue({ items: [chatMessage({ sequence: 1 })], hasMore: false });
    api.markConversationRead.mockImplementation(async () => {
      await new Promise((resolve) => setTimeout(resolve, 10));
      serverUnread = 0;
    });
  });

  it("clears the header badge and the list badge once the open conversation is read", async () => {
    const view = openThreadAndWatchBadges();
    await waitFor(() => expect(view.result.current.thread.state.status).toBe("ready"));
    await waitFor(() => expect(view.result.current.conversations.data).toBeDefined());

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
    await waitFor(() => expect(api.fetchConversations.mock.calls.length).toBeGreaterThanOrEqual(2));
    await waitFor(() => expect(view.result.current.conversations.isFetching).toBe(false));
    await waitFor(() => expect(view.result.current.conversations.data?.[0].unreadCount).toBe(0));
  });

  it("clears the badges when a conversation with waiting messages is opened", async () => {
    serverUnread = 3;
    const view = openThreadAndWatchBadges();

    await waitFor(() => expect(view.result.current.thread.state.status).toBe("ready"));
    await waitFor(() => expect(api.markConversationRead).toHaveBeenCalledWith("c-1", 1));
    await waitFor(() => expect(view.result.current.badge).toBe(0));
    await waitFor(() => expect(view.result.current.conversations.isFetching).toBe(false));
    expect(view.result.current.conversations.data?.[0].unreadCount).toBe(0);
  });
});
