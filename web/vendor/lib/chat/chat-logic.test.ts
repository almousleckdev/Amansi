import { describe, expect, it } from "vitest";
import { chatConversation, chatEvent, chatMessage, supportConversation } from "@/components/chat/testing/chat-fixtures";
import { applyChatEventToConversations } from "./apply-chat-event-to-conversations";
import { chatNoticeText } from "./chat-notice-text";
import { chatSocketUrl } from "./chat-socket-url";
import { formatClock, formatDayLabel, formatListStamp, isSameDay } from "./format-chat-time";
import { mergeChatMessages } from "./merge-chat-messages";
import { parseChatEvent } from "./parse-chat-event";

describe("parseChatEvent", () => {
  const message = {
    id: "m1",
    conversationId: "c1",
    sequence: 3,
    senderRole: "CUSTOMER",
    kind: "TEXT",
    body: "Hello",
    imageUrl: null,
    createdAt: "2026-10-08T12:00:00Z",
    clientMessageId: "client-1",
  };

  it("reads a message event and works out who sent it from the role of the panel", () => {
    const fromCustomer = parseChatEvent(JSON.stringify({ type: "MESSAGE", conversationId: "c1", message }), "VENDOR");
    const fromMe = parseChatEvent(JSON.stringify({ type: "MESSAGE", conversationId: "c1", message: { ...message, senderRole: "VENDOR" } }), "VENDOR");

    expect(fromCustomer?.message?.mine).toBe(false);
    expect(fromCustomer?.message?.body).toBe("Hello");
    expect(fromMe?.message?.mine).toBe(true);
  });

  it("reads typing, presence and read events", () => {
    expect(parseChatEvent(JSON.stringify({ type: "TYPING", conversationId: "c1", role: "CUSTOMER" }), "VENDOR")?.role).toBe("CUSTOMER");
    expect(parseChatEvent(JSON.stringify({ type: "PRESENCE", conversationId: "c1", role: "CUSTOMER", online: true }), "VENDOR")?.online).toBe(true);
    expect(parseChatEvent(JSON.stringify({ type: "READ", conversationId: "c1", role: "CUSTOMER", sequence: 4 }), "VENDOR")?.sequence).toBe(4);
  });

  it("ignores anything it does not understand", () => {
    expect(parseChatEvent("not json", "VENDOR")).toBeNull();
    expect(parseChatEvent(JSON.stringify({ type: "SOMETHING_NEW" }), "VENDOR")).toBeNull();
  });
});

describe("mergeChatMessages", () => {
  it("keeps confirmed messages in sequence order and unsent ones last", () => {
    const pending = chatMessage({ sequence: null, mine: true, sendState: "sending" });

    const merged = mergeChatMessages([pending, chatMessage({ sequence: 3 })], [chatMessage({ sequence: 1 }), chatMessage({ sequence: 2 })]);

    expect(merged.map((message) => message.sequence)).toEqual([1, 2, 3, null]);
  });

  it("replaces an unsent message by its confirmed copy and never duplicates", () => {
    const pending = chatMessage({ sequence: null, mine: true, clientMessageId: "client-5", sendState: "sending" });
    const confirmed = chatMessage({ sequence: 5, mine: true, clientMessageId: "client-5" });

    const once = mergeChatMessages([pending], [confirmed]);
    const twice = mergeChatMessages(once, [confirmed]);

    expect(once).toHaveLength(1);
    expect(once[0].sequence).toBe(5);
    expect(once[0].sendState).toBe("sent");
    expect(twice).toHaveLength(1);
  });

  it("never moves a message back from read to sent", () => {
    const read = chatMessage({ sequence: 2, mine: true, status: "READ" });

    const merged = mergeChatMessages([read], [chatMessage({ sequence: 2, mine: true, status: "SENT" })]);

    expect(merged[0].status).toBe("READ");
  });
});

describe("applyChatEventToConversations", () => {
  const list = [supportConversation(), chatConversation({ id: "c-1", lastMessageAt: "2026-10-08T10:00:00Z" }), chatConversation({ id: "c-2", lastMessageAt: "2026-10-08T09:00:00Z" })];

  it("moves a chat with a new message up, under support, and counts it unread", () => {
    const updated = applyChatEventToConversations(list, chatEvent({ type: "MESSAGE", conversationId: "c-2", message: chatMessage({ sequence: 4, conversationId: "c-2", createdAt: "2026-10-08T11:00:00Z" }) }))!;

    expect(updated.map((conversation) => conversation.id)).toEqual(["support", "c-2", "c-1"]);
    expect(updated[1].unreadCount).toBe(1);
    expect(updated[1].lastMessage?.body).toBe("hello");
  });

  it("does not count my own message as unread", () => {
    const updated = applyChatEventToConversations(list, chatEvent({ type: "MESSAGE", conversationId: "c-1", message: chatMessage({ sequence: 4, mine: true }) }))!;

    expect(updated.find((conversation) => conversation.id === "c-1")?.unreadCount).toBe(0);
  });

  it("asks for a reload when the chat is not in the list yet", () => {
    expect(applyChatEventToConversations(list, chatEvent({ type: "MESSAGE", conversationId: "new", message: chatMessage({ sequence: 1 }) }))).toBeNull();
  });

  it("closes a chat that ended and follows who is online", () => {
    const ended = applyChatEventToConversations(list, chatEvent({ type: "CONVERSATION_ENDED", conversationId: "c-1" }))!;
    expect(ended.find((conversation) => conversation.id === "c-1")).toMatchObject({ status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" });

    const online = applyChatEventToConversations(list, chatEvent({ type: "PRESENCE", conversationId: "c-1", role: "CUSTOMER", online: true }))!;
    expect(online.find((conversation) => conversation.id === "c-1")?.counterpart.online).toBe(true);
  });

  it("leaves the list alone for events that do not change it", () => {
    expect(applyChatEventToConversations(list, chatEvent({ type: "TYPING", role: "CUSTOMER" }))).toBe(list);
  });
});

describe("small helpers", () => {
  it("turns the API address into a WebSocket address", () => {
    expect(chatSocketUrl("http://localhost:8080", "/ws")).toBe("ws://localhost:8080/ws");
    expect(chatSocketUrl("https://api.amansi.test/", "/ws")).toBe("wss://api.amansi.test/ws");
  });

  it("explains why a chat is closed", () => {
    expect(chatNoticeText("CHAT_ENDED")).toBe("This order has ended. You can view the chat history.");
    expect(chatNoticeText("CHAT_RIDER_NOT_ASSIGNED")).toBe("A rider has not accepted this order yet.");
    expect(chatNoticeText(null)).toBe("You cannot send messages in this chat.");
  });

  it("formats times and days", () => {
    const now = new Date(2026, 9, 8, 20, 0);
    expect(formatClock(new Date(2026, 9, 8, 9, 5).toISOString())).toBe("09:05");
    expect(formatListStamp(new Date(2026, 9, 8, 9, 5).toISOString(), now)).toBe("09:05");
    expect(formatListStamp(new Date(2026, 9, 7, 9, 5).toISOString(), now)).toBe("7 Oct");
    expect(formatDayLabel(new Date(2026, 9, 8, 9, 5).toISOString(), now)).toBe("Today");
    expect(formatDayLabel(new Date(2026, 9, 7, 9, 5).toISOString(), now)).toBe("Yesterday");
    expect(formatDayLabel(new Date(2026, 9, 1, 9, 5).toISOString(), now)).toBe("1 October 2026");
    expect(isSameDay(new Date(2026, 9, 8, 1).toISOString(), new Date(2026, 9, 8, 23).toISOString())).toBe(true);
  });
});
