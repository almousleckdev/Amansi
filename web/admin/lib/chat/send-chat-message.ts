import type { ChatMessageKind } from "./chat-message-kind";

export type SendChatMessage = { clientMessageId: string; kind: ChatMessageKind; body?: string; imageId?: string; voiceId?: string };
