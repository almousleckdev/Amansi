"use client";

import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { formatListStamp } from "@/lib/chat/format-chat-time";
import { messagePreview } from "@/lib/chat/message-preview";
import { cn } from "@/lib/utils";
import { ChatAvatar } from "./chat-avatar";

type ConversationListItemProps = { conversation: ChatConversation; selected: boolean; now: Date; onSelect: () => void };

function previewOf(conversation: ChatConversation): string {
  const last = conversation.lastMessage;
  if (!last) return conversation.orderReference ? `Order ${conversation.orderReference}` : "";
  const text = messagePreview(last);
  return last.mine ? `You: ${text}` : text;
}

export function ConversationListItem({ conversation, selected, now, onSelect }: ConversationListItemProps) {
  const unread = conversation.unreadCount;
  const ended = conversation.status === "ENDED";
  return (
    <button
      type="button"
      onClick={onSelect}
      aria-current={selected}
      className={cn("flex w-full items-center gap-3 px-3 py-2.5 text-left transition-colors hover:bg-muted/60", selected && "bg-muted")}
    >
      <ChatAvatar counterpart={conversation.counterpart} showOnline />
      <span className="min-w-0 flex-1">
        <span className="flex items-baseline gap-1.5">
          <span className={cn("truncate text-sm", unread > 0 ? "font-semibold" : "font-medium")}>{conversation.counterpart.displayName}</span>
          {conversation.kind !== "SUPPORT" && conversation.orderReference ? (
            <span className="shrink-0 text-[11px] text-muted-foreground">{conversation.orderReference}</span>
          ) : null}
        </span>
        <span className={cn("block truncate text-xs", unread > 0 ? "text-foreground" : "text-muted-foreground")}>
          {ended ? `Ended · ${previewOf(conversation)}` : previewOf(conversation)}
        </span>
      </span>
      <span className="flex shrink-0 flex-col items-end gap-1">
        {conversation.lastMessageAt ? <span className="text-[11px] text-muted-foreground">{formatListStamp(conversation.lastMessageAt, now)}</span> : null}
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
