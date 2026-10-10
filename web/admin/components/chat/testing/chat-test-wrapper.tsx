import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import type { ReactNode } from "react";
import type { ChatRole } from "@/lib/chat/chat-role";
import { ChatContext } from "../chat-context";
import type { FakeChatSocket } from "./fake-chat-socket";

export function chatTestWrapper(socket: FakeChatSocket, options: { selfRole?: ChatRole; connected?: boolean; client?: QueryClient } = {}) {
  const client = options.client ?? new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return function Wrapper({ children }: { children: ReactNode }) {
    return (
      <QueryClientProvider client={client}>
        <ChatContext.Provider value={{ socket: socket.asChatSocket(), connected: options.connected ?? false, selfRole: options.selfRole ?? "VENDOR" }}>
          {children}
        </ChatContext.Provider>
      </QueryClientProvider>
    );
  };
}
