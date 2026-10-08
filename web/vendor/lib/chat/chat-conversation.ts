import type { ChatCounterpart } from "./chat-counterpart";
import type { ChatMessage } from "./chat-message";

export type ChatConversation = {
  id: string;
  kind: "CUSTOMER_VENDOR" | "VENDOR_RIDER" | "CUSTOMER_RIDER" | "SUPPORT";
  orderId: string | null;
  orderReference: string | null;
  status: "ACTIVE" | "ENDED";
  canSend: boolean;
  blockedCode: string | null;
  blockedMessage: string | null;
  counterpart: ChatCounterpart;
  lastMessage: ChatMessage | null;
  unreadCount: number;
  lastSequence: number;
  lastMessageAt: string | null;
};
