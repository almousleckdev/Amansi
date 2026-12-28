"use client";

import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { chatRoleLabel } from "@/lib/chat/chat-role-label";
import { formatListStamp } from "@/lib/chat/format-chat-time";
import { messagePreview } from "@/lib/chat/message-preview";
import { cn } from "@/lib/utils";
import { ChatAvatar } from "./chat-avatar";

type ThreadListItemProps = { thread: ChatConversation; selected: boolean; now: Date; onSelect: () => void };

function previewOf(thread: ChatConversation): string {
  const last = thread.lastMessage;
  if (!last) return "No messages yet";
  const text = messagePreview(last);
  return last.mine ? `You: ${text}` : text;
}

export function ThreadListItem({ thread, selected, now, onSelect }: ThreadListItemProps) {
  const unread = thread.unreadCount;
  return (
    <button
      type="button"
      onClick={onSelect}
      aria-current={selected}
      className={cn("flex w-full items-center gap-3 px-3 py-2.5 text-left transition-colors hover:bg-muted/60", selected && "bg-muted")}
    >
      <ChatAvatar counterpart={thread.counterpart} showOnline />
      <span className="min-w-0 flex-1">
        <span className="flex items-baseline gap-1.5">
          <span className={cn("truncate text-sm", unread > 0 ? "font-semibold" : "font-medium")}>{thread.counterpart.displayName}</span>
          <span className="shrink-0 text-[11px] text-muted-foreground">{chatRoleLabel(thread.counterpart.role)}</span>
        </span>
        <span className={cn("block truncate text-xs", unread > 0 ? "text-foreground" : "text-muted-foreground")}>{previewOf(thread)}</span>
      </span>
      <span className="flex shrink-0 flex-col items-end gap-1">
        {thread.lastMessageAt ? <span className="text-[11px] text-muted-foreground">{formatListStamp(thread.lastMessageAt, now)}</span> : null}
        {unread > 0 ? (
          <span data-testid="chat-unread-badge" className="min-w-4.5 rounded-full bg-primary px-1.5 py-0.5 text-center text-[10px] font-semibold text-primary-foreground">
            {unread > 99 ? "99+" : unread}
          </span>
        ) : (
          <span className="h-4" />
        )}
      </span>
    </button>
  );
}
