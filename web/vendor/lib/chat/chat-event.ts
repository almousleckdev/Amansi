import type { ChatEventType } from "./chat-event-type";
import type { ChatMessage } from "./chat-message";
import type { ChatRole } from "./chat-role";

export type ChatEvent = {
  type: ChatEventType;
  conversationId: string | null;
  message: ChatMessage | null;
  role: ChatRole | null;
  sequence: number | null;
  online: boolean | null;
};
