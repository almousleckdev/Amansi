import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { useState, type ReactNode } from "react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";
import { ChatContext } from "./chat-context";
import { chatConversation, chatEvent, chatMessage } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchConversation: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(),
  uploadChatImage: vi.fn(),
}));

vi.mock("@/lib/chat/chat-api", () => api);

import { useConversationThread } from "./use-conversation-thread";

let socket: FakeChatSocket;
let nextSequence: number;

function load(history = [chatMessage({ sequence: 1 }), chatMessage({ sequence: 2 })], conversation = chatConversation()) {
  api.fetchConversation.mockResolvedValue(conversation);
  api.fetchMessages.mockImplementation(async (_id: string, options: { before?: number; after?: number } = {}) => {
    if (options.after !== undefined) {
      const newer = history.filter((message) => message.sequence! > options.after!);
      return { items: newer, hasMore: false };
    }
    return { items: history, hasMore: false };
  });
}

async function open(connected = false) {
  const view = renderHook(() => useConversationThread("c-1"), { wrapper: chatTestWrapper(socket, { connected }) });
  await waitFor(() => expect(view.result.current.state.status).toBe("ready"));
  return view;
}

describe("useConversationThread", () => {
  beforeEach(() => {
    vi.useRealTimers();
    Object.values(api).forEach((mock) => mock.mockReset());
    socket = new FakeChatSocket();
    nextSequence = 100;
    api.markConversationRead.mockResolvedValue(undefined);
    api.sendMessage.mockImplementation(async (_id: string, message: { clientMessageId: string; kind: "TEXT" | "IMAGE"; body?: string; imageId?: string }) =>
      chatMessage({
        sequence: nextSequence++,
        mine: true,
        body: message.body ?? null,
        kind: message.kind,
        imageUrl: message.imageId ? `https://img.test/${message.imageId}.png` : null,
        clientMessageId: message.clientMessageId,
      }),
    );
    api.uploadChatImage.mockResolvedValue({ imageId: "img-1", url: "https://img.test/img-1.png" });
    URL.createObjectURL = vi.fn(() => "blob:preview");
    URL.revokeObjectURL = vi.fn();
    load();
  });

  it("loads the conversation and its newest messages, then marks them read", async () => {
    const { result } = await open();

    expect(result.current.state.messages.map((message) => message.sequence)).toEqual([1, 2]);
    expect(result.current.state.conversation?.canSend).toBe(true);
    await waitFor(() => expect(api.markConversationRead).toHaveBeenCalledWith("c-1", 2));
  });

  it("reports a conversation that cannot be loaded", async () => {
    api.fetchConversation.mockRejectedValue(new ApiError({ status: 404, detail: "not found" }));
    const view = renderHook(() => useConversationThread("c-1"), { wrapper: chatTestWrapper(socket) });

    await waitFor(() => expect(view.result.current.state.status).toBe("error"));
  });

  it("shows a sent message at once as sending and confirms it with the real sequence", async () => {
    const { result } = await open();
    let sending: Promise<void>;
    act(() => {
      sending = result.current.sendText("  Hello  ");
    });

    expect(result.current.state.messages.at(-1)).toMatchObject({ body: "Hello", sendState: "sending", sequence: null, mine: true });
    await act(async () => {
      await sending;
    });

    const last = result.current.state.messages.at(-1)!;
    expect(last).toMatchObject({ sendState: "sent", sequence: 100 });
    expect(result.current.state.messages).toHaveLength(3);
  });

  it("ignores an empty message", async () => {
    const { result } = await open();

    await act(async () => {
      await result.current.sendText("   ");
    });

    expect(api.sendMessage).not.toHaveBeenCalled();
  });

  it("the echo of my own message over the socket does not duplicate it", async () => {
    const { result } = await open();
    await act(async () => {
      await result.current.sendText("Hello");
    });
    const sent = result.current.state.messages.at(-1)!;

    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: { ...sent, status: "SENT" } })));

    expect(result.current.state.messages.filter((message) => message.body === "Hello")).toHaveLength(1);
  });

  it("marks a failed message and retries it with the same client id", async () => {
    const { result } = await open();
    api.sendMessage.mockRejectedValueOnce(new ApiError({ status: 0, detail: "network" }));
    await act(async () => {
      await result.current.sendText("Hello");
    });
    const failed = result.current.state.messages.at(-1)!;
    expect(failed.sendState).toBe("failed");

    await act(async () => {
      await result.current.retry(failed.clientMessageId);
    });

    expect(result.current.state.messages.at(-1)).toMatchObject({ sendState: "sent", sequence: 100 });
    const ids = api.sendMessage.mock.calls.map((call) => call[1].clientMessageId);
    expect(ids).toEqual([failed.clientMessageId, failed.clientMessageId]);
  });

  it("closes the box when the server says the chat ended", async () => {
    const { result } = await open();
    api.sendMessage.mockRejectedValueOnce(new ApiError({ status: 409, detail: "ended", code: "CHAT_ENDED" }));

    await act(async () => {
      await result.current.sendText("Too late");
    });

    expect(result.current.state.conversation).toMatchObject({ status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" });
    expect(result.current.state.messages.at(-1)?.sendState).toBe("failed");
  });

  it("does not send when the chat does not allow it", async () => {
    load([chatMessage({ sequence: 1 })], chatConversation({ canSend: false, status: "ENDED", blockedCode: "CHAT_ENDED" }));
    const { result } = await open();

    await act(async () => {
      await result.current.sendText("Hello");
    });

    expect(api.sendMessage).not.toHaveBeenCalled();
  });

  it("uploads a photo once even when sending it has to be retried", async () => {
    const { result } = await open();
    api.sendMessage.mockRejectedValueOnce(new ApiError({ status: 0, detail: "network" }));
    const file = new File(["x"], "a.png", { type: "image/png" });

    await act(async () => {
      await result.current.sendImage(file);
    });
    const failed = result.current.state.messages.at(-1)!;
    expect(failed).toMatchObject({ kind: "IMAGE", sendState: "failed", localPreviewUrl: "blob:preview" });

    await act(async () => {
      await result.current.retry(failed.clientMessageId);
    });

    expect(api.uploadChatImage).toHaveBeenCalledTimes(1);
    expect(result.current.state.messages.at(-1)).toMatchObject({ sendState: "sent", imageUrl: "https://img.test/img-1.png" });
  });

  it("adds a message from the other side in order and marks it read", async () => {
    const { result } = await open();

    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 3, body: "Ready!" }) })));

    expect(result.current.state.messages.map((message) => message.sequence)).toEqual([1, 2, 3]);
    await waitFor(() => expect(api.markConversationRead).toHaveBeenCalledWith("c-1", 3));
  });

  it("shows each message once and ignores other conversations", async () => {
    const { result } = await open();
    const event = chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 3 }) });

    act(() => {
      socket.emit(event);
      socket.emit(event);
      socket.emit(chatEvent({ type: "MESSAGE", conversationId: "other", message: chatMessage({ sequence: 9, conversationId: "other" }) }));
    });

    expect(result.current.state.messages).toHaveLength(3);
  });

  it("moves delivered and read ticks forward only on my messages", async () => {
    load([chatMessage({ sequence: 1, mine: true }), chatMessage({ sequence: 2, mine: true }), chatMessage({ sequence: 3 })]);
    const { result } = await open();

    act(() => socket.emit(chatEvent({ type: "DELIVERED", role: "CUSTOMER", sequence: 2 })));
    expect(result.current.state.messages.map((message) => message.status)).toEqual(["DELIVERED", "DELIVERED", "SENT"]);

    act(() => {
      socket.emit(chatEvent({ type: "READ", role: "CUSTOMER", sequence: 1 }));
      socket.emit(chatEvent({ type: "DELIVERED", role: "CUSTOMER", sequence: 2 }));
    });
    expect(result.current.state.messages.map((message) => message.status)).toEqual(["READ", "DELIVERED", "SENT"]);
  });

  it("shows the other side typing and hides it after a few seconds", async () => {
    const { result } = await open();
    vi.useFakeTimers();

    act(() => socket.emit(chatEvent({ type: "TYPING", role: "CUSTOMER" })));
    expect(result.current.state.counterpartTyping).toBe(true);

    act(() => {
      vi.advanceTimersByTime(3000);
    });
    expect(result.current.state.counterpartTyping).toBe(true);

    act(() => {
      vi.advanceTimersByTime(2000);
    });
    expect(result.current.state.counterpartTyping).toBe(false);
  });

  it("stops showing typing as soon as the message arrives", async () => {
    const { result } = await open();
    act(() => socket.emit(chatEvent({ type: "TYPING", role: "CUSTOMER" })));
    expect(result.current.state.counterpartTyping).toBe(true);

    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 3 }) })));

    expect(result.current.state.counterpartTyping).toBe(false);
  });

  it("follows the other side going online and offline", async () => {
    const { result } = await open();

    act(() => socket.emit(chatEvent({ type: "PRESENCE", role: "CUSTOMER", online: true })));
    expect(result.current.state.conversation?.counterpart.online).toBe(true);

    act(() => socket.emit(chatEvent({ type: "PRESENCE", role: "CUSTOMER", online: false })));
    expect(result.current.state.conversation?.counterpart.online).toBe(false);
  });

  it("closes the box the moment the order ends", async () => {
    const { result } = await open();

    act(() => socket.emit(chatEvent({ type: "CONVERSATION_ENDED" })));

    expect(result.current.state.conversation).toMatchObject({ status: "ENDED", canSend: false });
  });

  it("sends the typing signal at most every two seconds and never in a closed chat", async () => {
    const { result } = await open();
    const now = vi.spyOn(Date, "now");

    now.mockReturnValue(10_000);
    result.current.notifyTyping();
    now.mockReturnValue(11_000);
    result.current.notifyTyping();
    now.mockReturnValue(13_000);
    result.current.notifyTyping();

    expect(socket.typed).toEqual(["c-1", "c-1"]);
    now.mockRestore();

    load([chatMessage({ sequence: 1 })], chatConversation({ canSend: false, status: "ENDED" }));
    const closed = await open();
    closed.result.current.notifyTyping();
    expect(socket.typed).toHaveLength(2);
  });

  it("loads older messages when asked and puts them first", async () => {
    const newest = [chatMessage({ sequence: 11 }), chatMessage({ sequence: 12 })];
    api.fetchConversation.mockResolvedValue(chatConversation());
    api.fetchMessages.mockImplementation(async (_id: string, options: { before?: number } = {}) =>
      options.before === undefined ? { items: newest, hasMore: true } : { items: [chatMessage({ sequence: 9 }), chatMessage({ sequence: 10 })], hasMore: false },
    );
    const { result } = await open();
    expect(result.current.state.hasMoreOlder).toBe(true);

    await act(async () => {
      await result.current.loadOlder();
    });

    expect(result.current.state.messages.map((message) => message.sequence)).toEqual([9, 10, 11, 12]);
    expect(result.current.state.hasMoreOlder).toBe(false);
    expect(api.fetchMessages).toHaveBeenLastCalledWith("c-1", { before: 11, limit: 30 });
  });

  it("asks only for what came after the last message seen when the connection comes back", async () => {
    let setConnected: (connected: boolean) => void = () => undefined;
    function Wrapper({ children }: { children: ReactNode }) {
      const [connected, update] = useState(false);
      setConnected = update;
      return (
        <QueryClientProvider client={new QueryClient()}>
          <ChatContext.Provider value={{ socket: socket.asChatSocket(), connected, selfRole: "VENDOR" }}>{children}</ChatContext.Provider>
        </QueryClientProvider>
      );
    }
    const view = renderHook(() => useConversationThread("c-1"), { wrapper: Wrapper });
    await waitFor(() => expect(view.result.current.state.status).toBe("ready"));
    load([chatMessage({ sequence: 1 }), chatMessage({ sequence: 2 }), chatMessage({ sequence: 3, body: "missed one" }), chatMessage({ sequence: 4, body: "missed two" })]);
    api.fetchMessages.mockClear();

    act(() => setConnected(true));

    await waitFor(() => expect(view.result.current.state.messages.map((message) => message.sequence)).toEqual([1, 2, 3, 4]));
    expect(api.fetchMessages).toHaveBeenCalledWith("c-1", { after: 2, limit: 50 });
    expect(api.fetchMessages.mock.calls.every((call) => call[1].before === undefined)).toBe(true);
  });
});
