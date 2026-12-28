"use client";

import type { ChatMessage } from "@/lib/chat/chat-message";
import { formatClock } from "@/lib/chat/format-chat-time";
import { cn } from "@/lib/utils";
import { MessageStatusIcon } from "./message-status-icon";
import { VoiceMessage } from "./voice-message";

type MessageBubbleProps = {
  message: ChatMessage;
  onRetry: (clientMessageId: string) => void;
  onOpenImage: (url: string) => void;
};

export function MessageBubble({ message, onRetry, onOpenImage }: MessageBubbleProps) {
  const image = message.imageUrl ?? message.localPreviewUrl ?? null;
  return (
    <div className={cn("flex flex-col px-4 py-0.5", message.mine ? "items-end" : "items-start")}>
      <div
        className={cn(
          "max-w-[78%] rounded-2xl px-3 py-2 text-sm",
          message.mine ? "rounded-br-sm bg-primary text-primary-foreground" : "rounded-bl-sm bg-muted text-foreground",
          message.kind === "IMAGE" && "p-1",
        )}
      >
        {message.kind === "IMAGE" ? (
          <button
            type="button"
            className="block overflow-hidden rounded-xl"
            disabled={!message.imageUrl}
            onClick={() => message.imageUrl && onOpenImage(message.imageUrl)}
            aria-label="Open photo"
          >
            {image ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img src={image} alt="Photo" className="size-48 object-cover" />
            ) : (
              <span className="flex size-24 items-center justify-center text-xs">Photo unavailable</span>
            )}
          </button>
        ) : null}
        {message.kind === "VOICE" ? <VoiceMessage message={message} /> : null}
        {message.body ? <p className={cn("whitespace-pre-wrap break-words", message.kind === "IMAGE" && "px-2 pt-1")}>{message.body}</p> : null}
        <span className={cn("mt-0.5 flex items-center justify-end gap-1 text-[10px]", message.mine ? "text-primary-foreground/70" : "text-muted-foreground", message.kind === "IMAGE" && "px-2 pb-1")}>
          {formatClock(message.createdAt)}
          {message.mine ? <MessageStatusIcon message={message} /> : null}
        </span>
      </div>
      {message.sendState === "failed" ? (
        <button type="button" className="mt-0.5 text-[11px] text-destructive" onClick={() => onRetry(message.clientMessageId)}>
          Not sent. Click to retry
        </button>
      ) : null}
    </div>
  );
}
