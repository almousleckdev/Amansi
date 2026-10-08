import type { ChatConversation } from "./chat-conversation";
import type { ChatEvent } from "./chat-event";

function byActivity(a: ChatConversation, b: ChatConversation): number {
  if ((a.kind === "SUPPORT") !== (b.kind === "SUPPORT")) return a.kind === "SUPPORT" ? -1 : 1;
  return (b.lastMessageAt ?? "").localeCompare(a.lastMessageAt ?? "");
}

export function applyChatEventToConversations(list: ChatConversation[], event: ChatEvent): ChatConversation[] | null {
  const id = event.conversationId;
  if (!id) return list;
  const known = list.some((conversation) => conversation.id === id);
  switch (event.type) {
    case "MESSAGE": {
      const message = event.message;
      if (!message || !known) return null;
      return list
        .map((conversation) =>
          conversation.id === id
            ? {
                ...conversation,
                lastMessage: message,
                lastSequence: message.sequence ?? conversation.lastSequence,
                lastMessageAt: message.createdAt,
                unreadCount: message.mine ? 0 : conversation.unreadCount + 1,
              }
            : conversation,
        )
        .sort(byActivity);
    }
    case "CONVERSATION_ENDED":
      return list.map((conversation) =>
        conversation.id === id ? { ...conversation, status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" } : conversation,
      );
    case "PRESENCE":
      return list.map((conversation) =>
        conversation.id === id && conversation.counterpart.role === event.role
          ? { ...conversation, counterpart: { ...conversation.counterpart, online: event.online === true } }
          : conversation,
      );
    default:
      return list;
  }
}
