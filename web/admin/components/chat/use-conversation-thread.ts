"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { useQueryClient } from "@tanstack/react-query";
import {
  fetchConversation,
  fetchMessages,
  markConversationRead,
} from "@/lib/chat/chat-api";
import type { ChatEvent } from "@/lib/chat/chat-event";
import { CHAT_CONVERSATIONS_KEY, CHAT_THREADS_KEY, CHAT_UNREAD_KEY } from "@/lib/chat/chat-queries";
import { mergeChatMessages } from "@/lib/chat/merge-chat-messages";
import { INITIAL_THREAD, type ThreadState } from "./thread-state";
import { useChat } from "./use-chat";
import { useChatEvents } from "./use-chat-events";
import { useMessageDelivery } from "./use-message-delivery";

const PAGE_SIZE = 30;
const TYPING_VISIBLE_MS = 4_000;
const TYPING_THROTTLE_MS = 2_000;

const STATUS_ORDER = { SENT: 0, DELIVERED: 1, READ: 2 } as const;

export function useConversationThread(conversationId: string) {
  const queryClient = useQueryClient();
  const { socket, connected, selfRole } = useChat();
  const [state, setState] = useState<ThreadState>(INITIAL_THREAD);
  const latest = useRef<ThreadState>(INITIAL_THREAD);
  const readUpTo = useRef(0);
  const typingTimer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);
  const lastTypingSent = useRef(0);

  const update = useCallback((change: (previous: ThreadState) => ThreadState) => {
    const next = change(latest.current);
    latest.current = next;
    setState(next);
  }, []);

  const markRead = useCallback(async () => {
    const newest = [...latest.current.messages].reverse().find((message) => message.sequence !== null)?.sequence ?? null;
    if (newest === null || newest <= readUpTo.current || document.visibilityState === "hidden") return;
    readUpTo.current = newest;
    try {
      await markConversationRead(conversationId, newest);
    } catch {
      readUpTo.current = 0;
      return;
    }
    void queryClient.invalidateQueries({ queryKey: CHAT_CONVERSATIONS_KEY });
    void queryClient.invalidateQueries({ queryKey: CHAT_THREADS_KEY });
    void queryClient.invalidateQueries({ queryKey: CHAT_UNREAD_KEY });
  }, [conversationId, queryClient]);

  useEffect(() => {
    let cancelled = false;
    readUpTo.current = 0;
    (async () => {
      try {
        const [conversation, page] = await Promise.all([fetchConversation(conversationId), fetchMessages(conversationId, { limit: PAGE_SIZE })]);
        if (cancelled) return;
        update(() => ({ ...INITIAL_THREAD, status: "ready", conversation, messages: page.items, hasMoreOlder: page.hasMore }));
        void markRead();
      } catch {
        if (!cancelled) update((previous) => ({ ...previous, status: "error" }));
      }
    })();
    return () => {
      cancelled = true;
      clearTimeout(typingTimer.current);
    };
  }, [conversationId, markRead, update]);

  const catchUp = useCallback(async () => {
    const current = latest.current;
    if (current.status !== "ready") return;
    try {
      let after = [...current.messages].reverse().find((message) => message.sequence !== null)?.sequence ?? 0;
      let more = true;
      while (more) {
        const page = await fetchMessages(conversationId, { after, limit: 50 });
        update((previous) => ({ ...previous, messages: mergeChatMessages(previous.messages, page.items) }));
        more = page.hasMore && page.items.length > 0;
        if (page.items.length > 0) after = page.items[page.items.length - 1].sequence ?? after;
      }
      const conversation = await fetchConversation(conversationId);
      update((previous) => ({ ...previous, conversation }));
      void markRead();
    } catch {
      return;
    }
  }, [conversationId, markRead, update]);

  useEffect(() => {
    if (connected) void catchUp();
  }, [connected, catchUp]);

  useEffect(() => {
    const onVisible = () => {
      if (document.visibilityState === "visible") void markRead();
    };
    document.addEventListener("visibilitychange", onVisible);
    return () => document.removeEventListener("visibilitychange", onVisible);
  }, [markRead]);

  const advanceStatus = useCallback(
    (status: "DELIVERED" | "READ", sequence: number | null) => {
      if (sequence === null) return;
      update((previous) => ({
        ...previous,
        messages: previous.messages.map((message) =>
          message.mine && message.sequence !== null && message.sequence <= sequence && (message.status === null || STATUS_ORDER[message.status] < STATUS_ORDER[status])
            ? { ...message, status }
            : message,
        ),
      }));
    },
    [update],
  );

  useChatEvents((event: ChatEvent) => {
    if (event.conversationId !== conversationId || latest.current.status !== "ready") return;
    const counterpartRole = latest.current.conversation?.counterpart.role;
    switch (event.type) {
      case "MESSAGE": {
        const message = event.message;
        if (!message) return;
        update((previous) => ({
          ...previous,
          messages: mergeChatMessages(previous.messages, [message]),
          counterpartTyping: message.mine ? previous.counterpartTyping : false,
        }));
        if (!message.mine) void markRead();
        return;
      }
      case "TYPING":
        if (event.role === counterpartRole) {
          update((previous) => ({ ...previous, counterpartTyping: true }));
          clearTimeout(typingTimer.current);
          typingTimer.current = setTimeout(() => update((previous) => ({ ...previous, counterpartTyping: false })), TYPING_VISIBLE_MS);
        }
        return;
      case "PRESENCE":
        if (event.role === counterpartRole) {
          update((previous) => ({
            ...previous,
            conversation: previous.conversation && { ...previous.conversation, counterpart: { ...previous.conversation.counterpart, online: event.online === true } },
          }));
        }
        return;
      case "DELIVERED":
        advanceStatus("DELIVERED", event.sequence);
        return;
      case "READ":
        advanceStatus("READ", event.sequence);
        return;
      case "CONVERSATION_ENDED":
        update((previous) => ({
          ...previous,
          conversation: previous.conversation && { ...previous.conversation, status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" },
        }));
    }
  });

  const delivery = useMessageDelivery({ conversationId, selfRole, latest, update });

  const loadOlder = useCallback(async () => {
    const current = latest.current;
    const before = current.messages.find((message) => message.sequence !== null)?.sequence ?? null;
    if (current.loadingOlder || !current.hasMoreOlder || before === null) return;
    update((previous) => ({ ...previous, loadingOlder: true }));
    try {
      const page = await fetchMessages(conversationId, { before, limit: PAGE_SIZE });
      update((previous) => ({ ...previous, messages: mergeChatMessages(previous.messages, page.items), hasMoreOlder: page.hasMore, loadingOlder: false }));
    } catch {
      update((previous) => ({ ...previous, loadingOlder: false }));
    }
  }, [conversationId, update]);

  const notifyTyping = useCallback(() => {
    if (!latest.current.conversation?.canSend) return;
    const now = Date.now();
    if (now - lastTypingSent.current < TYPING_THROTTLE_MS) return;
    lastTypingSent.current = now;
    socket.typing(conversationId);
  }, [conversationId, socket]);

  return { state, ...delivery, loadOlder, notifyTyping, markRead };
}
