import type { ChatMessage } from "./chat-message";

export type ServerMessage = Omit<ChatMessage, "sendState" | "body" | "imageUrl"> & { body?: string | null; imageUrl?: string | null };
