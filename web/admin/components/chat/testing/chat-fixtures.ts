import type { ChatConversation } from "@/lib/chat/chat-conversation";
import type { ChatEvent } from "@/lib/chat/chat-event";
import type { ChatMessage } from "@/lib/chat/chat-message";

export function chatMessage(overrides: Partial<ChatMessage> & { sequence: number | null }): ChatMessage {
  const sequence = overrides.sequence;
  return {
    id: `m-${sequence ?? "pending"}`,
    conversationId: "c-1",
    senderRole: overrides.mine ? "VENDOR" : "CUSTOMER",
    mine: false,
    kind: "TEXT",
    body: "hello",
    imageUrl: null,
    createdAt: new Date(Date.UTC(2026, 9, 8, 12, sequence ?? 59)).toISOString(),
    clientMessageId: `client-${sequence ?? "pending"}`,
    status: "SENT",
    sendState: "sent",
    ...overrides,
  };
}

export function chatConversation(overrides: Partial<ChatConversation> = {}): ChatConversation {
  return {
    id: "c-1",
    kind: "CUSTOMER_VENDOR",
    orderId: "o-1",
    orderReference: "AMS-1",
    status: "ACTIVE",
    canSend: true,
    blockedCode: null,
    blockedMessage: null,
    counterpart: { role: "CUSTOMER", displayName: "Awa", avatarUrl: null, online: false },
    lastMessage: null,
    unreadCount: 0,
    lastSequence: 0,
    lastMessageAt: null,
    ...overrides,
  };
}

export function supportConversation(overrides: Partial<ChatConversation> = {}): ChatConversation {
  return chatConversation({
    id: "support",
    kind: "SUPPORT",
    orderId: null,
    orderReference: null,
    counterpart: { role: "SUPPORT", displayName: "Naddina Support", avatarUrl: null, online: true },
    ...overrides,
  });
}

export function chatEvent(overrides: Partial<ChatEvent> & Pick<ChatEvent, "type">): ChatEvent {
  return { conversationId: "c-1", message: null, role: null, sequence: null, online: null, ...overrides };
}

export function supportThread(overrides: Partial<ChatConversation> = {}): ChatConversation {
  return chatConversation({
    id: "t-1",
    kind: "SUPPORT",
    orderId: null,
    orderReference: null,
    counterpart: { role: "CUSTOMER", displayName: "Awa", avatarUrl: null, online: false },
    ...overrides,
  });
}
