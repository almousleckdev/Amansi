import type { AdminNotification } from "./admin-notification";

export const DELIVERY_CODE_LOCKED = "DELIVERY_CODE_LOCKED";

export type NotificationParty = { role: string; name: string | null; phone: string | null };

export type NotificationView = {
  title: string;
  summary: string;
  parties: NotificationParty[];
  places: { label: string; value: string }[];
  actionHref: string | null;
  actionLabel: string | null;
};

function lockedView(params: Record<string, string>): NotificationView {
  return {
    title: `Delivery code locked · ${params.orderReference ?? "order"}`,
    summary: `The rider entered a wrong delivery code ${params.failedAttempts ?? "several"} times. The delivery is locked until you step in.`,
    parties: [
      { role: "Rider", name: params.driverName ?? null, phone: params.driverPhone ?? null },
      { role: "Customer", name: params.customerName ?? null, phone: params.customerPhone ?? null },
      { role: "Vendor", name: params.vendorName ?? null, phone: params.vendorPhone ?? null },
    ],
    places: [
      { label: "Pickup", value: params.vendorAddress ?? "" },
      { label: "Drop-off", value: params.dropoffAddress ?? "" },
    ].filter((place) => place.value !== ""),
    actionHref: params.deliveryId ? `/deliveries?delivery=${encodeURIComponent(params.deliveryId)}` : "/deliveries",
    actionLabel: "Open delivery",
  };
}

export function notificationView(notification: AdminNotification): NotificationView {
  if (notification.type === DELIVERY_CODE_LOCKED) return lockedView(notification.params);
  return {
    title: notification.type.replaceAll("_", " ").toLowerCase(),
    summary: "",
    parties: [],
    places: [],
    actionHref: null,
    actionLabel: null,
  };
}
