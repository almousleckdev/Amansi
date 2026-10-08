"use client";

import { Trash2 } from "lucide-react";
import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { ConversationListItem } from "./conversation-list-item";

type ConversationRowProps = {
  conversation: ChatConversation;
  selected: boolean;
  now: Date;
  onSelect: () => void;
  onDelete: () => void;
};

export function ConversationRow({ conversation, selected, now, onSelect, onDelete }: ConversationRowProps) {
  return (
    <div className="group relative">
      <ConversationListItem conversation={conversation} selected={selected} now={now} onSelect={onSelect} />
      {conversation.kind === "SUPPORT" ? null : (
        <button
          type="button"
          aria-label={`Delete conversation with ${conversation.counterpart.displayName}`}
          className="absolute top-2 right-2 hidden rounded-md p-1.5 text-muted-foreground hover:bg-destructive/10 hover:text-destructive group-hover:block focus-visible:block"
          onClick={onDelete}
        >
          <Trash2 className="size-4" />
        </button>
      )}
    </div>
  );
}
