import { clientFetch } from "@/lib/api/client";
import type { NotificationPage } from "./notification-page";
import type { UnreadCount } from "./unread-count";

export const NOTIFICATIONS_KEY = ["admin-notifications"] as const;
export const NOTIFICATIONS_REFETCH_INTERVAL_MS = 15_000;
export const NOTIFICATIONS_PAGE_SIZE = 20;
export const NOTIFICATIONS_POPOVER_SIZE = 8;

export const fetchNotifications = (page: number, size = NOTIFICATIONS_PAGE_SIZE) =>
  clientFetch<NotificationPage>(`/api/notifications?page=${page}&size=${size}`);

export const fetchUnreadCount = () => clientFetch<UnreadCount>("/api/notifications/unread-count");

export const markNotificationRead = (id: string) =>
  clientFetch<void>(`/api/notifications/${encodeURIComponent(id)}/read`, { method: "POST" });

export const markAllNotificationsRead = () => clientFetch<void>("/api/notifications/read-all", { method: "POST" });
