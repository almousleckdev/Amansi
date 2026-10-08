import type { ChatConversation } from "./chat-conversation";

export function isPastOrderChat(conversation: ChatConversation): boolean {
  return conversation.status === "ENDED" && conversation.kind !== "SUPPORT" && conversation.orderReference !== null;
}
