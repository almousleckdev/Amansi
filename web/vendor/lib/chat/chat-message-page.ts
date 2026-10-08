import type { ChatMessage } from "./chat-message";

export type ChatMessagePage = { items: ChatMessage[]; hasMore: boolean };
