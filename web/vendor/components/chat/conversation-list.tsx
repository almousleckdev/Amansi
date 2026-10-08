"use client";

import { useState } from "react";
import { Skeleton } from "@/components/ui/skeleton";
import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { isPastOrderChat } from "@/lib/chat/is-past-order-chat";
import { ConversationRow } from "./conversation-row";
import { DeleteConversationDialog } from "./delete-conversation-dialog";
import { PastOrdersToggle } from "./past-orders-toggle";
import { useDeleteConversation } from "./use-delete-conversation";

type ConversationListProps = {
  conversations: ChatConversation[] | undefined;
  loading: boolean;
  failed: boolean;
  selectedId: string | null;
  onSelect: (id: string) => void;
  onDeleted: (id: string) => void;
  onRetry: () => void;
};

export function ConversationList({ conversations, loading, failed, selectedId, onSelect, onDeleted, onRetry }: ConversationListProps) {
  const now = new Date();
  const [pastExpanded, setPastExpanded] = useState(false);
  const [pending, setPending] = useState<string | null>(null);
  const deletion = useDeleteConversation(onDeleted);

  if (loading) {
    return (
      <div className="flex flex-col gap-2 p-3">
        <Skeleton className="h-12 w-full" />
        <Skeleton className="h-12 w-full" />
        <Skeleton className="h-12 w-full" />
      </div>
    );
  }
  if (failed || !conversations) {
    return (
      <div className="p-4 text-center text-sm text-muted-foreground">
        We could not load your messages.{" "}
        <button type="button" className="underline" onClick={onRetry}>
          Try again
        </button>
      </div>
    );
  }
  const current = conversations.filter((conversation) => !isPastOrderChat(conversation));
  const past = conversations.filter(isPastOrderChat);
  const row = (conversation: ChatConversation) => (
    <li key={conversation.id}>
      <ConversationRow
        conversation={conversation}
        selected={conversation.id === selectedId}
        now={now}
        onSelect={() => onSelect(conversation.id)}
        onDelete={() => setPending(conversation.id)}
      />
    </li>
  );
  return (
    <>
      <ul className="divide-y">
        {current.map(row)}
        {past.length > 0 ? (
          <li>
            <PastOrdersToggle count={past.length} expanded={pastExpanded} onToggle={() => setPastExpanded((value) => !value)} />
          </li>
        ) : null}
        {pastExpanded ? past.map(row) : null}
      </ul>
      <DeleteConversationDialog
        open={pending !== null}
        onCancel={() => setPending(null)}
        onConfirm={() => {
          if (pending) deletion.mutate(pending);
          setPending(null);
        }}
      />
    </>
  );
}
