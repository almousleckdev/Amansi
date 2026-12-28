"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Composer } from "./composer";
import { ChatImageViewer } from "./chat-image-viewer";
import { EndedNotice } from "./ended-notice";
import { ReadOnlyNotice } from "./read-only-notice";
import { MessageList } from "./message-list";
import { ThreadHeader } from "./thread-header";
import { useConversationThread } from "./use-conversation-thread";

type ConversationThreadProps = { conversationId: string; canReply: boolean; onBack?: () => void };

export function ConversationThread({ conversationId, canReply, onBack }: ConversationThreadProps) {
  const thread = useConversationThread(conversationId);
  const { state } = thread;
  const [viewing, setViewing] = useState<string | null>(null);

  if (state.status === "loading") {
    return (
      <div className="flex flex-1 flex-col gap-2 p-4">
        <Skeleton className="h-12 w-1/2" />
        <Skeleton className="h-10 w-2/3 self-end" />
        <Skeleton className="h-10 w-1/2" />
      </div>
    );
  }
  if (state.status === "error" || !state.conversation) {
    return (
      <div className="flex flex-1 flex-col items-center justify-center gap-3 p-6 text-center">
        <p className="text-sm text-muted-foreground">We could not load this conversation.</p>
        <Button type="button" variant="outline" size="sm" onClick={() => window.location.reload()}>
          Try again
        </Button>
      </div>
    );
  }
  const { conversation } = state;
  return (
    <div className="flex h-full min-h-0 flex-1 flex-col">
      <ThreadHeader conversation={conversation} typing={state.counterpartTyping} onBack={onBack} />
      <MessageList
        messages={state.messages}
        hasMoreOlder={state.hasMoreOlder}
        loadingOlder={state.loadingOlder}
        onLoadOlder={() => void thread.loadOlder()}
        onRetry={(clientMessageId) => void thread.retry(clientMessageId)}
        onOpenImage={setViewing}
      />
      {conversation.canSend && !canReply ? (
        <ReadOnlyNotice />
      ) : conversation.canSend ? (
        <Composer
          onSend={(text) => void thread.sendText(text)}
          onImage={(file) => void thread.sendImage(file)}
          onVoice={(recording) => void thread.sendVoice(recording)}
          onTyping={thread.notifyTyping}
        />
      ) : (
        <EndedNotice blockedCode={conversation.blockedCode} />
      )}
      <ChatImageViewer url={viewing} onClose={() => setViewing(null)} />
    </div>
  );
}
