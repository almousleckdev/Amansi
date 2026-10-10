import { useEffect } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { fetchChatUnread } from "@/lib/chat/chat-api";
import { CHAT_UNREAD_KEY } from "@/lib/chat/chat-queries";
import { useChat } from "./use-chat";
import { useChatEvents } from "./use-chat-events";

export function useChatUnread(): number {
  const queryClient = useQueryClient();
  const { connected } = useChat();
  const query = useQuery({ queryKey: CHAT_UNREAD_KEY, queryFn: fetchChatUnread });

  useChatEvents((event) => {
    if (event.type === "MESSAGE" && event.message && !event.message.mine) {
      void queryClient.invalidateQueries({ queryKey: CHAT_UNREAD_KEY });
    }
  });

  useEffect(() => {
    if (connected) void queryClient.invalidateQueries({ queryKey: CHAT_UNREAD_KEY });
  }, [connected, queryClient]);

  return query.data?.unread ?? 0;
}
