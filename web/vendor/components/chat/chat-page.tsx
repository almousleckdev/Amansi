"use client";

import { Suspense } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { MessageSquare } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { ConversationList } from "./conversation-list";
import { ConversationThread } from "./conversation-thread";
import { useConversations } from "./use-conversations";

function ChatLayout() {
  const router = useRouter();
  const pathname = usePathname();
  const selectedId = useSearchParams().get("conversation");
  const conversations = useConversations();

  function select(id: string | null) {
    router.replace(id ? `${pathname}?conversation=${id}` : pathname);
  }

  return (
    <div className="flex min-h-[28rem] flex-1 flex-col gap-4">
      <PageHeader title="Messages" description="Talk to your customers and riders about an order, or contact Naddina Support." />
      <div className="grid min-h-0 flex-1 grid-rows-[minmax(0,1fr)] overflow-hidden rounded-xl border bg-card md:grid-cols-[20rem_1fr]">
        <aside className={selectedId ? "hidden overflow-y-auto border-r md:block" : "overflow-y-auto border-r"}>
          <ConversationList
            conversations={conversations.data}
            loading={conversations.isLoading}
            failed={conversations.isError}
            selectedId={selectedId}
            onSelect={select}
            onDeleted={(id) => (id === selectedId ? select(null) : undefined)}
            onRetry={() => void conversations.refetch()}
          />
        </aside>
        <section className={selectedId ? "flex h-full min-h-0 flex-col" : "hidden h-full min-h-0 flex-col md:flex"}>
          {selectedId ? (
            <ConversationThread key={selectedId} conversationId={selectedId} onBack={() => select(null)} />
          ) : (
            <div className="flex flex-1 flex-col items-center justify-center gap-2 text-muted-foreground">
              <MessageSquare className="size-8" />
              <p className="text-sm">Select a conversation</p>
            </div>
          )}
        </section>
      </div>
    </div>
  );
}

export function ChatPage() {
  return (
    <Suspense>
      <ChatLayout />
    </Suspense>
  );
}
