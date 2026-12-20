"use client";

import { Suspense, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { MessageSquare } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { useAuth } from "@/components/providers/auth-provider";
import { ConversationThread } from "./conversation-thread";
import { ThreadFilter } from "./thread-filter";
import { ThreadList } from "./thread-list";
import { useSupportThreads } from "./use-support-threads";

function InboxLayout() {
  const router = useRouter();
  const pathname = usePathname();
  const { can } = useAuth();
  const selectedId = useSearchParams().get("thread");
  const [unreadOnly, setUnreadOnly] = useState(false);
  const threads = useSupportThreads(unreadOnly);

  function select(id: string | null) {
    router.replace(id ? `${pathname}?thread=${id}` : pathname);
  }

  return (
    <div className="flex min-h-[28rem] flex-1 flex-col gap-4">
      <PageHeader title="Support chat" description="Messages from customers, restaurants and riders who contacted Naddina Support." />
      <div className="grid min-h-0 flex-1 grid-rows-[minmax(0,1fr)] overflow-hidden rounded-xl border bg-card md:grid-cols-[22rem_1fr]">
        <aside className={selectedId ? "hidden overflow-y-auto border-r md:block" : "overflow-y-auto border-r"}>
          <ThreadFilter unreadOnly={unreadOnly} onChange={setUnreadOnly} />
          <ThreadList
            threads={threads.threads}
            loading={threads.isLoading}
            failed={threads.isError}
            hasMore={threads.hasNextPage}
            loadingMore={threads.isFetchingNextPage}
            selectedId={selectedId}
            emptyText={unreadOnly ? "Nothing unread. You are all caught up." : "No one has contacted support yet."}
            onSelect={select}
            onLoadMore={() => void threads.fetchNextPage()}
            onRetry={() => void threads.refetch()}
          />
        </aside>
        <section className={selectedId ? "flex h-full min-h-0 flex-col" : "hidden h-full min-h-0 flex-col md:flex"}>
          {selectedId ? (
            <ConversationThread key={selectedId} conversationId={selectedId} canReply={can("SUPPORT_MANAGE")} onBack={() => select(null)} />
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

export function SupportInbox() {
  return (
    <Suspense>
      <InboxLayout />
    </Suspense>
  );
}
