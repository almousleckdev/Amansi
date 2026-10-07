"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { BellOff } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { NotificationItem } from "@/components/notifications/notification-item";
import {
  NOTIFICATIONS_KEY,
  NOTIFICATIONS_PAGE_SIZE,
  NOTIFICATIONS_REFETCH_INTERVAL_MS,
  fetchNotifications,
  markAllNotificationsRead,
  markNotificationRead,
} from "@/lib/notifications/queries";
import type { AdminNotification } from "@/lib/notifications/admin-notification";
import { ApiError } from "@/types/api-error";

export function NotificationsPage() {
  const queryClient = useQueryClient();
  const [page, setPage] = useState(0);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...NOTIFICATIONS_KEY, "page", page],
    queryFn: () => fetchNotifications(page),
    placeholderData: keepPreviousData,
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
  });
  const notifications = data?.items ?? [];

  const refreshAll = () => queryClient.invalidateQueries({ queryKey: NOTIFICATIONS_KEY });

  const readOne = useMutation({ mutationFn: (id: string) => markNotificationRead(id), onSuccess: refreshAll });
  const readAll = useMutation({
    mutationFn: markAllNotificationsRead,
    onSuccess: refreshAll,
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "Could not mark them as read."),
  });

  const open = (notification: AdminNotification) => {
    if (!notification.read) readOne.mutate(notification.id);
  };

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Notifications"
        description="Platform alerts that need an admin, with everyone you may need to contact."
        actions={
          <Button variant="outline" onClick={() => readAll.mutate()} disabled={readAll.isPending || notifications.every((item) => item.read)}>
            Mark all as read
          </Button>
        }
      />

      {isLoading ? <Skeleton className="h-40 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState
          message={error instanceof ApiError ? error.message : undefined}
          traceId={error instanceof ApiError ? error.traceId : undefined}
          onRetry={() => refetch()}
        />
      ) : null}

      {!isLoading && !isError && notifications.length === 0 ? (
        <EmptyState icon={BellOff} title="You're all caught up" description="New platform alerts will appear here." />
      ) : null}

      <div className="flex flex-col gap-3">
        {notifications.map((notification) => (
          <NotificationItem key={notification.id} notification={notification} onOpen={open} />
        ))}
      </div>

      {data && data.total > NOTIFICATIONS_PAGE_SIZE ? (
        <PaginationBar page={page} size={NOTIFICATIONS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}
    </div>
  );
}
