import type { ChatConversation } from "./chat-conversation";

export type SupportThreadPage = { items: ChatConversation[]; page: number; size: number; total: number };
