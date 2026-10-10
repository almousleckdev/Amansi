"use client";

import { Skeleton } from "@/components/ui/skeleton";
import { Button } from "@/components/ui/button";
import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { ThreadListItem } from "./thread-list-item";

type ThreadListProps = {
  threads: ChatConversation[];
  loading: boolean;
  failed: boolean;
  hasMore: boolean;
  loadingMore: boolean;
  selectedId: string | null;
  emptyText: string;
  onSelect: (id: string) => void;
  onLoadMore: () => void;
  onRetry: () => void;
};

export function ThreadList({ threads, loading, failed, hasMore, loadingMore, selectedId, emptyText, onSelect, onLoadMore, onRetry }: ThreadListProps) {
  const now = new Date();
  if (loading) {
    return (
      <div className="flex flex-col gap-2 p-3">
        <Skeleton className="h-12 w-full" />
        <Skeleton className="h-12 w-full" />
        <Skeleton className="h-12 w-full" />
      </div>
    );
  }
  if (failed) {
    return (
      <div className="p-4 text-center text-sm text-muted-foreground">
        We could not load the conversations.{" "}
        <button type="button" className="underline" onClick={onRetry}>
          Try again
        </button>
      </div>
    );
  }
  if (threads.length === 0) return <p className="p-6 text-center text-sm text-muted-foreground">{emptyText}</p>;
  return (
    <div>
      <ul className="divide-y">
        {threads.map((thread) => (
          <li key={thread.id}>
            <ThreadListItem thread={thread} selected={thread.id === selectedId} now={now} onSelect={() => onSelect(thread.id)} />
          </li>
        ))}
      </ul>
      {hasMore ? (
        <div className="p-3 text-center">
          <Button type="button" variant="outline" size="sm" disabled={loadingMore} onClick={onLoadMore}>
            {loadingMore ? "Loading…" : "Load more"}
          </Button>
        </div>
      ) : null}
    </div>
  );
}
