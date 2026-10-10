import type { ChatConversation } from "@/lib/chat/chat-conversation";
import type { ChatMessage } from "@/lib/chat/chat-message";

export type ThreadState = {
  status: "loading" | "ready" | "error";
  conversation: ChatConversation | null;
  messages: ChatMessage[];
  hasMoreOlder: boolean;
  loadingOlder: boolean;
  counterpartTyping: boolean;
};

export const INITIAL_THREAD: ThreadState = {
  status: "loading",
  conversation: null,
  messages: [],
  hasMoreOlder: false,
  loadingOlder: false,
  counterpartTyping: false,
};
