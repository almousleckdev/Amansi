import { ArrowLeft } from "lucide-react";
import { Button } from "@/components/ui/button";
import type { ChatConversation } from "@/lib/chat/chat-conversation";
import { ChatAvatar } from "./chat-avatar";
import { TypingLabel } from "./typing-label";

type ThreadHeaderProps = { conversation: ChatConversation; typing: boolean; onBack?: () => void };

export function ThreadHeader({ conversation, typing, onBack }: ThreadHeaderProps) {
  const { counterpart } = conversation;
  const subtitle =
    conversation.status === "ENDED"
      ? "Ended"
      : conversation.kind === "SUPPORT"
        ? null
        : conversation.orderReference
          ? `Order ${conversation.orderReference}`
          : null;
  const presence = counterpart.online ? "Online" : "Offline";
  return (
    <div className="flex items-center gap-3 border-b px-3 py-2.5">
      {onBack ? (
        <Button type="button" variant="ghost" size="icon" aria-label="Back to messages" className="md:hidden" onClick={onBack}>
          <ArrowLeft />
        </Button>
      ) : null}
      <div className="flex flex-col items-center gap-1">
        <ChatAvatar counterpart={counterpart} showOnline />
        {typing ? <TypingLabel /> : null}
      </div>
      <div className="min-w-0">
        <p className="truncate text-sm font-medium">{counterpart.displayName}</p>
        <p data-testid="chat-thread-status" className={subtitle === null && counterpart.online ? "text-xs text-success" : "text-xs text-muted-foreground"}>
          {subtitle ?? presence}
        </p>
      </div>
    </div>
  );
}
