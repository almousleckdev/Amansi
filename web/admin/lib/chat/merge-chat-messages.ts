import type { ChatMessage } from "./chat-message";
import type { ChatMessageStatus } from "./chat-message-status";

const ORDER: Record<ChatMessageStatus, number> = { SENT: 0, DELIVERED: 1, READ: 2 };

function furthest(existing: ChatMessage, incoming: ChatMessage): ChatMessageStatus | null {
  if (existing.status === null) return incoming.status;
  if (incoming.status === null) return existing.status;
  return ORDER[existing.status] >= ORDER[incoming.status] ? existing.status : incoming.status;
}

export function mergeChatMessages(current: ChatMessage[], incoming: ChatMessage[]): ChatMessage[] {
  const byClientId = new Map<string, ChatMessage>(current.map((message) => [message.clientMessageId, message]));
  for (const message of incoming) {
    const existing = byClientId.get(message.clientMessageId);
    byClientId.set(
      message.clientMessageId,
      existing && existing.sequence !== null ? { ...message, status: furthest(existing, message) } : message,
    );
  }
  const all = [...byClientId.values()];
  const confirmed = all.filter((message) => message.sequence !== null).sort((a, b) => a.sequence! - b.sequence!);
  const pending = all.filter((message) => message.sequence === null).sort((a, b) => a.createdAt.localeCompare(b.createdAt));
  return [...confirmed, ...pending];
}
