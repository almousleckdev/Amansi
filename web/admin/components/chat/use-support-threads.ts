import { useEffect } from "react";
import { useInfiniteQuery, useQueryClient } from "@tanstack/react-query";
import { fetchSupportThreads } from "@/lib/chat/chat-api";
import { CHAT_KEY, CHAT_THREADS_KEY } from "@/lib/chat/chat-queries";
import { useChat } from "./use-chat";
import { useChatEvents } from "./use-chat-events";

export const THREADS_PAGE_SIZE = 20;

export function useSupportThreads(unreadOnly: boolean) {
  const queryClient = useQueryClient();
  const { connected } = useChat();
  const query = useInfiniteQuery({
    queryKey: [...CHAT_THREADS_KEY, unreadOnly],
    initialPageParam: 0,
    queryFn: ({ pageParam }) => fetchSupportThreads({ unreadOnly, page: pageParam, size: THREADS_PAGE_SIZE }),
    getNextPageParam: (last) => ((last.page + 1) * last.size < last.total ? last.page + 1 : undefined),
  });

  useChatEvents((event) => {
    if (event.type === "MESSAGE" || event.type === "READ" || event.type === "CONVERSATION_ENDED") {
      void queryClient.invalidateQueries({ queryKey: CHAT_THREADS_KEY });
    }
  });

  useEffect(() => {
    if (connected) void queryClient.invalidateQueries({ queryKey: CHAT_KEY });
  }, [connected, queryClient]);

  return { ...query, threads: query.data?.pages.flatMap((page) => page.items) ?? [] };
}
