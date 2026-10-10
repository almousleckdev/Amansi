"use client";

import { Fragment, useEffect, useRef } from "react";
import { formatDayLabel, isSameDay } from "@/lib/chat/format-chat-time";
import type { ChatMessage } from "@/lib/chat/chat-message";
import { DaySeparator } from "./day-separator";
import { MessageBubble } from "./message-bubble";
import { OrderDivider } from "./order-divider";

type MessageListProps = {
  messages: ChatMessage[];
  hasMoreOlder: boolean;
  loadingOlder: boolean;
  onLoadOlder: () => void;
  onRetry: (clientMessageId: string) => void;
  onOpenImage: (url: string) => void;
};

const NEAR_TOP_PX = 80;

export function MessageList({ messages, hasMoreOlder, loadingOlder, onLoadOlder, onRetry, onOpenImage }: MessageListProps) {
  const container = useRef<HTMLDivElement>(null);
  const bottom = useRef<HTMLDivElement>(null);
  const newest = messages.length > 0 ? messages[messages.length - 1].clientMessageId : null;
  const previousNewest = useRef<string | null>(null);

  useEffect(() => {
    if (newest !== previousNewest.current) {
      bottom.current?.scrollIntoView?.({ block: "end" });
      previousNewest.current = newest;
    }
  }, [newest]);

  const now = new Date();
  return (
    <div
      ref={container}
      data-testid="chat-messages"
      className="min-h-0 flex-1 overflow-y-auto py-2"
      onScroll={(event) => {
        if (event.currentTarget.scrollTop < NEAR_TOP_PX && hasMoreOlder) onLoadOlder();
      }}
    >
      {loadingOlder ? <p className="py-2 text-center text-xs text-muted-foreground">Loading earlier messages…</p> : null}
      {messages.length === 0 ? <p className="py-10 text-center text-sm text-muted-foreground">No messages yet. Say hello.</p> : null}
      {messages.map((message, index) => (
        <Fragment key={message.clientMessageId}>
          {index === 0 || !isSameDay(messages[index - 1].createdAt, message.createdAt) ? (
            <DaySeparator label={formatDayLabel(message.createdAt, now)} />
          ) : null}
          {message.orderReference && message.orderReference !== (index === 0 ? null : messages[index - 1].orderReference) ? (
            <OrderDivider reference={message.orderReference} />
          ) : null}
          <MessageBubble message={message} onRetry={onRetry} onOpenImage={onOpenImage} />
        </Fragment>
      ))}
      <div ref={bottom} />
    </div>
  );
}
