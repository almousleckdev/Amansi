import { useEffect, useRef } from "react";
import type { ChatEvent } from "@/lib/chat/chat-event";
import { useChat } from "./use-chat";

export function useChatEvents(handler: (event: ChatEvent) => void): void {
  const { socket } = useChat();
  const latest = useRef(handler);
  useEffect(() => {
    latest.current = handler;
  });
  useEffect(() => socket.onEvent((event) => latest.current(event)), [socket]);
}
