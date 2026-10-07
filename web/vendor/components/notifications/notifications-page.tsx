"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Bell, CheckCheck } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { NotificationItem } from "@/components/notifications/notification-item";
import { useNotificationActions } from "@/components/notifications/use-notification-actions";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import {
  NOTIFICATIONS_KEY,
  NOTIFICATIONS_PAGE_SIZE,
  NOTIFICATIONS_REFETCH_INTERVAL_MS,
  fetchNotifications,
} from "@/lib/notifications/queries";
import { ApiError } from "@/types/api-error";

export function NotificationsPage() {
  const [page, setPage] = useState(0);
  const actions = useNotificationActions();
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...NOTIFICATIONS_KEY, "page", page],
    queryFn: () => fetchNotifications(page),
    placeholderData: keepPreviousData,
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
  });
  const items = data?.items ?? [];
  const hasUnread = items.some((notification) => !notification.read);

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Notifications"
        description="New orders, table requests, reviews and subscription updates for your restaurant."
        actions={
          <Button variant="outline" size="sm" onClick={actions.readAll} disabled={!hasUnread || actions.readingAll}>
            <CheckCheck className="size-4" />
            Mark all as read
          </Button>
        }
      />

      {isLoading ? <Skeleton className="h-24 w-full rounded-2xl" /> : null}

      {isError ? <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} /> : null}

      {data && items.length === 0 ? (
        <EmptyState icon={Bell} title="No notification yet" description="You will see new orders and requests here as they arrive." />
      ) : null}

      {items.length > 0 ? (
        <ul className="flex flex-col gap-1 rounded-2xl border bg-card p-2">
          {items.map((notification) => (
            <li key={notification.id}>
              <NotificationItem notification={notification} onOpen={actions.open} />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > NOTIFICATIONS_PAGE_SIZE ? (
        <PaginationBar page={page} size={NOTIFICATIONS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}
    </div>
  );
}
