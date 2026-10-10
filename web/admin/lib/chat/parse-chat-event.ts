import type { ChatEvent } from "./chat-event";
import type { ChatEventType } from "./chat-event-type";
import type { ChatMessage } from "./chat-message";
import type { ChatRole } from "./chat-role";

const TYPES: ChatEventType[] = ["MESSAGE", "DELIVERED", "READ", "TYPING", "PRESENCE", "CONVERSATION_ENDED"];

type RawMessage = Omit<ChatMessage, "mine" | "status" | "sendState"> & { status?: ChatMessage["status"] };

export function parseChatEvent(body: string, selfRole: ChatRole): ChatEvent | null {
  let raw: Record<string, unknown>;
  try {
    raw = JSON.parse(body) as Record<string, unknown>;
  } catch {
    return null;
  }
  const type = raw.type as ChatEventType;
  if (!TYPES.includes(type)) return null;
  const message = raw.message as RawMessage | undefined;
  return {
    type,
    conversationId: (raw.conversationId as string | undefined) ?? null,
    message: message
      ? { ...message, body: message.body ?? null, imageUrl: message.imageUrl ?? null, mine: message.senderRole === selfRole, status: "SENT", sendState: "sent" }
      : null,
    role: (raw.role as ChatRole | undefined) ?? null,
    sequence: (raw.sequence as number | undefined) ?? null,
    online: (raw.online as boolean | undefined) ?? null,
  };
}
