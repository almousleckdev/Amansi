import { clientFetch } from "@/lib/api/client";
import type { NotificationPage } from "./notification-page";

export const NOTIFICATIONS_KEY = ["notifications"] as const;
export const UNREAD_COUNT_KEY = ["notifications", "unread-count"] as const;
export const NOTIFICATIONS_PAGE_SIZE = 20;
export const NOTIFICATIONS_REFETCH_INTERVAL_MS = 60_000;

export const fetchNotifications = (page: number, size = NOTIFICATIONS_PAGE_SIZE) =>
  clientFetch<NotificationPage>(`/api/notifications?page=${page}&size=${size}`);

export const fetchUnreadCount = () => clientFetch<{ unread: number }>("/api/notifications/unread-count");

export const markNotificationRead = (id: string) =>
  clientFetch<void>(`/api/notifications/${encodeURIComponent(id)}/read`, { method: "POST" });

export const markAllNotificationsRead = () => clientFetch<void>("/api/notifications/read-all", { method: "POST" });
