import { createContext } from "react";
import type { ChatRole } from "@/lib/chat/chat-role";
import type { ChatSocket } from "@/lib/chat/chat-socket";

export type ChatContextValue = { socket: ChatSocket; connected: boolean; selfRole: ChatRole };

export const ChatContext = createContext<ChatContextValue | null>(null);
