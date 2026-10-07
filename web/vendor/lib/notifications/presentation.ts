import type { VendorNotification } from "./vendor-notification";

export type NotificationText = { title: string; body: string | null; href: string };

const WHEN = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit", timeZone: "UTC" });

export function describeNotification({ type, params }: Pick<VendorNotification, "type" | "params">): NotificationText {
  switch (type) {
    case "NEW_ORDER":
      return { title: "New order", body: `Order ${params.orderReference} was paid and is waiting for you.`, href: "/orders/active" };
    case "ORDER_CANCELLED_BY_CUSTOMER":
      return {
        title: "Order cancelled",
        body: `The customer cancelled order ${params.orderReference}: ${params.reason}`,
        href: "/orders/history",
      };
    case "NEW_BOOKING_REQUEST":
      return {
        title: "New table request",
        body: `${params.partySize} ${params.partySize === "1" ? "guest" : "guests"} at ${params.locationName}, ${WHEN.format(new Date(params.startsAt))}.`,
        href: "/bookings",
      };
    case "REVIEW_RECEIVED":
      return { title: "New review", body: `A customer rated your restaurant ${params.rating} out of 5.`, href: "/reviews" };
    case "SUBSCRIPTION_LAPSED":
      return {
        title: "Subscription unpaid",
        body: "Your restaurant is suspended until the monthly subscription is paid.",
        href: "/finance/subscription",
      };
    case "SUBSCRIPTION_PAYMENT_RECORDED":
      return {
        title: "Subscription payment received",
        body: params.months === "1" ? "One month was added to your subscription." : `${params.months} months were added to your subscription.`,
        href: "/finance/subscription",
      };
    default:
      return { title: "Notification", body: null, href: "/dashboard" };
  }
}

export function formatNotificationTime(iso: string): string {
  return WHEN.format(new Date(iso));
}
