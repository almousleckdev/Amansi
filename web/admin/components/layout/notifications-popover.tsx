"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { Bell } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { notificationView } from "@/lib/notifications/presentation";
import {
  NOTIFICATIONS_KEY,
  NOTIFICATIONS_POPOVER_SIZE,
  NOTIFICATIONS_REFETCH_INTERVAL_MS,
  fetchNotifications,
  fetchUnreadCount,
} from "@/lib/notifications/queries";

export function NotificationsPopover() {
  const unread = useQuery({
    queryKey: [...NOTIFICATIONS_KEY, "unread"],
    queryFn: fetchUnreadCount,
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
  });
  const latest = useQuery({
    queryKey: [...NOTIFICATIONS_KEY, "latest"],
    queryFn: () => fetchNotifications(0, NOTIFICATIONS_POPOVER_SIZE),
    refetchInterval: NOTIFICATIONS_REFETCH_INTERVAL_MS,
  });
  const count = unread.data?.unread ?? 0;
  const items = latest.data?.items ?? [];

  return (
    <Popover>
      <PopoverTrigger asChild>
        <Button variant="ghost" size="icon" aria-label="Notifications" className="relative">
          <Bell />
          {count > 0 ? (
            <span className="absolute right-1 top-1 flex min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[10px] font-semibold leading-4 text-white">
              {count > 99 ? "99+" : count}
            </span>
          ) : null}
        </Button>
      </PopoverTrigger>
      <PopoverContent align="end" className="w-80 p-0">
        {items.length === 0 ? (
          <div className="flex flex-col items-center gap-2 p-6 text-center">
            <Bell className="size-6 text-muted-foreground" />
            <p className="text-sm font-medium">You&apos;re all caught up</p>
            <p className="text-xs text-muted-foreground">New platform alerts will appear here.</p>
          </div>
        ) : (
          <ul className="max-h-96 divide-y overflow-y-auto">
            {items.map((notification) => {
              const view = notificationView(notification);
              return (
                <li key={notification.id} className={notification.read ? "" : "bg-muted/40"}>
                  <Link href="/communication/notifications" className="block px-4 py-3 hover:bg-muted">
                    <p className="text-sm font-medium">{view.title}</p>
                    <p className="line-clamp-2 text-xs text-muted-foreground">{view.summary}</p>
                  </Link>
                </li>
              );
            })}
          </ul>
        )}
        <div className="border-t p-2 text-center">
          <Link href="/communication/notifications" className="text-sm font-medium text-primary hover:underline">
            See all notifications
          </Link>
        </div>
      </PopoverContent>
    </Popover>
  );
}
