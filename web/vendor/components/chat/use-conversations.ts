import { useEffect } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { applyChatEventToConversations } from "@/lib/chat/apply-chat-event-to-conversations";
import { fetchConversations } from "@/lib/chat/chat-api";
import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { CHAT_CONVERSATIONS_KEY } from "@/lib/chat/chat-queries";
import { useChat } from "./use-chat";
import { useChatEvents } from "./use-chat-events";

export function useConversations() {
  const queryClient = useQueryClient();
  const { connected } = useChat();
  const query = useQuery({ queryKey: CHAT_CONVERSATIONS_KEY, queryFn: fetchConversations });

  useChatEvents((event) => {
    const current = queryClient.getQueryData<ChatConversation[]>(CHAT_CONVERSATIONS_KEY);
    if (!current) return;
    const updated = applyChatEventToConversations(current, event);
    if (updated === null) {
      void queryClient.invalidateQueries({ queryKey: CHAT_CONVERSATIONS_KEY });
    } else if (updated !== current) {
      queryClient.setQueryData(CHAT_CONVERSATIONS_KEY, updated);
    }
  });

  useEffect(() => {
    if (connected) void queryClient.invalidateQueries({ queryKey: CHAT_CONVERSATIONS_KEY });
  }, [connected, queryClient]);

  return query;
}
