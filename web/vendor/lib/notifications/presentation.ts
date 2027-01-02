import type { VendorNotification } from "./vendor-notification";
import { WAITER_CALL_REASONS } from "./waiter-call-reasons";

export type NotificationText = { title: string; body: string | null; href: string };

const WHEN = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit", timeZone: "UTC" });

function describeTable(params: VendorNotification["params"]): string {
  const guests = params.partySize === "1" ? "guest" : "guests";
  return `${params.partySize} ${guests} at ${params.locationName}, ${WHEN.format(new Date(params.startsAt))}.`;
}

function offersPage(params: VendorNotification["params"]): string {
  return params.kind === "COUPON" ? "/promotions/coupons" : "/promotions/offers";
}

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
        body: describeTable(params),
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
    case "ORDER_RIDER_ASSIGNED":
      return { title: "Rider found", body: `A rider is coming to collect order ${params.orderReference}.`, href: "/orders/active" };
    case "ORDER_RIDER_AT_RESTAURANT":
      return { title: "The rider is here", body: `A rider is waiting for order ${params.orderReference}.`, href: "/orders/active" };
    case "ORDER_HANDED_TO_RIDER":
      return { title: "Order on its way", body: `The rider collected order ${params.orderReference}.`, href: "/orders/history" };
    case "ORDER_REACHED_CUSTOMER":
      return { title: "Order delivered", body: `Order ${params.orderReference} was delivered to the customer.`, href: "/orders/history" };
    case "ORDER_RIDER_LEFT":
      return { title: "Rider unavailable", body: `The rider gave up order ${params.orderReference}. We are looking for another one.`, href: "/orders/active" };
    case "ORDER_RIDER_NOT_FOUND":
      return { title: "No rider found", body: `Order ${params.orderReference} is waiting for a rider. The platform team has been told.`, href: "/orders/active" };
    case "ORDER_UNANSWERED":
      return { title: "Order cancelled without an answer", body: `Order ${params.orderReference} got no answer in time and was cancelled.`, href: "/orders/history" };
    case "NEW_TABLE_ORDER":
      return { title: `New order at table ${params.tableNumber}`, body: `Answer order ${params.orderReference} in the Naddina restaurant app.`, href: "/dashboard" };
    case "TABLE_ORDER_CANCELLED_BY_CUSTOMER":
      return { title: `Order cancelled at table ${params.tableNumber}`, body: `The customer cancelled order ${params.orderReference}.`, href: "/dashboard" };
    case "TABLE_ORDER_UNANSWERED":
      return { title: `Order closed at table ${params.tableNumber}`, body: `Order ${params.orderReference} got no answer in time and was cancelled.`, href: "/dashboard" };
    case "TABLE_CASH_ASKED":
      return { title: `Table ${params.tableNumber} wants to pay in cash`, body: "Collect the cash at the table.", href: "/dashboard" };
    case "TABLE_BILL_PAID":
      return { title: `Table ${params.tableNumber} has paid`, body: "The customer paid in the app.", href: "/dashboard" };
    case "TABLE_JOIN_ASKED":
      return { title: `Someone wants to join table ${params.tableNumber}`, body: "Accept or decline in the Naddina restaurant app.", href: "/dashboard" };
    case "TABLE_WAITER_CALLED":
      return {
        title: `Table ${params.tableNumber} is calling the waiter`,
        body: WAITER_CALL_REASONS[params.reason] ?? WAITER_CALL_REASONS.OTHER,
        href: "/dashboard",
      };
    case "BOOKING_CHANGED_BY_CUSTOMER":
      return { title: "Booking changed", body: `The customer now asks for ${describeTable(params)}`, href: "/bookings" };
    case "BOOKING_CANCELLED_BY_CUSTOMER":
      return { title: "Booking cancelled", body: `The customer cancelled ${describeTable(params)}`, href: "/bookings" };
    case "BOOKING_STILL_WAITING":
      return { title: "A table request is waiting", body: "Answer the customer before the request closes.", href: "/bookings" };
    case "BOOKING_CONFIRMED_BY_CUSTOMER":
      return { title: "A customer confirmed", body: `They are coming: ${describeTable(params)}`, href: "/bookings" };
    case "BOOKING_DAY_SUMMARY":
      return {
        title: "Today's bookings",
        body: `${params.bookings} ${params.bookings === "1" ? "booking" : "bookings"} at ${params.locationName}, the first at ${WHEN.format(new Date(params.startsAt))}.`,
        href: "/bookings",
      };
    case "BOOKING_IN_ONE_HOUR":
      return { title: "Booking in one hour", body: describeTable(params), href: "/bookings" };
    case "BOOKING_ATTENDANCE_DUE":
      return { title: "Has the customer arrived?", body: describeTable(params), href: "/bookings" };
    case "PARTY_REQUESTED":
      return { title: "New party request", body: `${describeTable(params)} Answer in the Naddina restaurant app.`, href: "/bookings" };
    case "PARTY_STILL_WAITING":
      return { title: "A party request is waiting", body: `${describeTable(params)} Answer in the Naddina restaurant app.`, href: "/bookings" };
    case "PARTY_ACCEPTED":
      return { title: "Party confirmed", body: `The customer accepted your offer: ${describeTable(params)}`, href: "/bookings" };
    case "PARTY_CANCELLED":
      return { title: "Party cancelled", body: `The customer cancelled: ${describeTable(params)}`, href: "/bookings" };
    case "SUBSCRIPTION_DUE_SOON":
      return { title: "Subscription due soon", body: `Your subscription is due on ${WHEN.format(new Date(params.dueAt))}.`, href: "/finance/subscription" };
    case "SUBSCRIPTION_OVERDUE":
      return { title: "Subscription payment due", body: `Pay before ${WHEN.format(new Date(params.suspendedAt))} to avoid being suspended.`, href: "/finance/subscription" };
    case "BUSINESS_APPROVED":
      return { title: "Restaurant approved", body: "Your restaurant can receive orders.", href: "/dashboard" };
    case "BUSINESS_REJECTED":
      return { title: "Application declined", body: params.reason, href: "/dashboard" };
    case "BUSINESS_SUSPENDED":
      return { title: "Restaurant suspended", body: params.reason, href: "/dashboard" };
    case "BUSINESS_REACTIVATED":
      return { title: "Restaurant reactivated", body: "Customers can see your restaurant again.", href: "/dashboard" };
    case "BUSINESS_DEACTIVATED":
      return { title: "Restaurant deactivated", body: params.reason, href: "/dashboard" };
    case "OFFER_APPROVED":
      return { title: "Offer approved", body: `"${params.offerName}" was approved.`, href: offersPage(params) };
    case "OFFER_REJECTED":
      return { title: "Offer declined", body: `"${params.offerName}" was declined: ${params.reason}`, href: offersPage(params) };
    case "OFFER_PAUSED":
      return { title: "Offer paused", body: `Naddina paused "${params.offerName}": ${params.reason}`, href: offersPage(params) };
    default:
      return { title: "Notification", body: null, href: "/dashboard" };
  }
}

export function formatNotificationTime(iso: string): string {
  return WHEN.format(new Date(iso));
}
