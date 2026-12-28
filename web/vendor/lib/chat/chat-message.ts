import type { ChatMessageKind } from "./chat-message-kind";
import type { ChatMessageStatus } from "./chat-message-status";
import type { ChatRole } from "./chat-role";
import type { ChatSendState } from "./chat-send-state";

export type ChatMessage = {
  id: string;
  conversationId: string;
  sequence: number | null;
  senderRole: ChatRole;
  mine: boolean;
  kind: ChatMessageKind;
  body: string | null;
  imageUrl: string | null;
  createdAt: string;
  clientMessageId: string;
  status: ChatMessageStatus | null;
  sendState: ChatSendState;
  localPreviewUrl?: string;
  voiceUrl?: string | null;
  voiceDurationMs?: number | null;
  orderReference?: string | null;
};
