import type { AdminNotification } from "./admin-notification";

export type NotificationPage = { items: AdminNotification[]; page: number; size: number; total: number };
