"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { Bell } from "lucide-react";
import { NotificationItem } from "@/components/notifications/notification-item";
import { useNotificationActions } from "@/components/notifications/use-notification-actions";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import {
  NOTIFICATIONS_KEY,
  NOTIFICATIONS_REFETCH_INTERVAL_MS,
  UNREAD_COUNT_KEY,
  fetchNotifications,
  fetchUnreadCount,
} from "@/lib/notifications/queries";

const PREVIEW_SIZE = 5;

export function NotificationsMenu() {
  const actions = useNotificationActions();
  const unread = useQuery({
    queryKey: UNREAD_COUNT_KEY,
    queryFn: fetchUnreadCount,
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });
  const latest = useQuery({
    queryKey: [...NOTIFICATIONS_KEY, "latest"],
    queryFn: () => fetchNotifications(0, PREVIEW_SIZE),
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
  });
  const count = unread.data?.unread ?? 0;
  const items = latest.data?.items ?? [];

  return (
    <Popover>
      <PopoverTrigger asChild>
        <Button variant="ghost" size="icon" aria-label={count > 0 ? `Notifications, ${count} unread` : "Notifications"} className="relative">
          <Bell />
          {count > 0 ? (
            <span className="absolute top-1 right-1 flex min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[10px] font-medium text-white">
              {count > 99 ? "99+" : count}
            </span>
          ) : null}
        </Button>
      </PopoverTrigger>
      <PopoverContent align="end" className="w-96 max-w-[calc(100vw-2rem)] p-2">
        {items.length === 0 ? (
          <div className="flex flex-col items-center gap-2 py-6 text-center">
            <Bell className="size-6 text-muted-foreground" />
            <p className="text-sm font-medium">You&apos;re all caught up</p>
            <p className="text-xs text-muted-foreground">New orders and requests will appear here.</p>
          </div>
        ) : (
          <ul className="flex flex-col gap-1">
            {items.map((notification) => (
              <li key={notification.id}>
                <NotificationItem notification={notification} onOpen={actions.open} />
              </li>
            ))}
          </ul>
        )}
        <Link href="/notifications" className="mt-1 block rounded-lg p-2 text-center text-sm font-medium text-primary hover:bg-muted/60">
          See all notifications
        </Link>
      </PopoverContent>
    </Popover>
  );
}
