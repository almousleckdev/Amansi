"use client";

import { useEffect, useMemo, useState } from "react";
import { ChatSocket } from "@/lib/chat/chat-socket";
import type { ChatRole } from "@/lib/chat/chat-role";
import { ChatContext } from "./chat-context";

const HIDDEN_GRACE_MS = 20_000;

type ChatProviderProps = {
  selfRole: ChatRole;
  apiBaseUrl?: string;
  createSocket?: (apiBaseUrl: string, selfRole: ChatRole) => ChatSocket;
  children: React.ReactNode;
};

export function ChatProvider({ selfRole, apiBaseUrl = process.env.NEXT_PUBLIC_API_BASE_URL ?? "", createSocket, children }: ChatProviderProps) {
  const socket = useMemo(
    () => (createSocket ?? ((url, role) => new ChatSocket(url, role)))(apiBaseUrl, selfRole),
    [apiBaseUrl, selfRole, createSocket],
  );
  const [connected, setConnected] = useState(false);

  useEffect(() => {
    const stopListening = socket.onConnection(setConnected);
    let hiddenTimer: ReturnType<typeof setTimeout> | undefined;
    const onVisibility = () => {
      if (document.hidden) {
        hiddenTimer = setTimeout(() => void socket.stop(), HIDDEN_GRACE_MS);
      } else {
        clearTimeout(hiddenTimer);
        socket.start();
      }
    };
    socket.start();
    document.addEventListener("visibilitychange", onVisibility);
    return () => {
      document.removeEventListener("visibilitychange", onVisibility);
      clearTimeout(hiddenTimer);
      stopListening();
      void socket.stop();
    };
  }, [socket]);

  const value = useMemo(() => ({ socket, connected, selfRole }), [socket, connected, selfRole]);
  return <ChatContext.Provider value={value}>{children}</ChatContext.Provider>;
}
