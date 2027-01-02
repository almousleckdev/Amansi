import Link from "next/link";
import { Bell, Bike, CalendarCheck, CalendarX, CircleAlert, PackageCheck, ShoppingBag, Star, Store, Tag, Utensils, Wallet } from "lucide-react";
import { describeNotification, formatNotificationTime } from "@/lib/notifications/presentation";
import type { VendorNotification } from "@/lib/notifications/vendor-notification";
import { cn } from "@/lib/utils";

const ICONS: Record<string, typeof Bell> = {
  NEW_ORDER: ShoppingBag,
  ORDER_CANCELLED_BY_CUSTOMER: CircleAlert,
  NEW_BOOKING_REQUEST: CalendarCheck,
  REVIEW_RECEIVED: Star,
  SUBSCRIPTION_LAPSED: CircleAlert,
  SUBSCRIPTION_PAYMENT_RECORDED: Wallet,
  ORDER_RIDER_ASSIGNED: Bike,
  ORDER_RIDER_AT_RESTAURANT: Bike,
  ORDER_HANDED_TO_RIDER: Bike,
  ORDER_REACHED_CUSTOMER: PackageCheck,
  ORDER_RIDER_LEFT: CircleAlert,
  ORDER_RIDER_NOT_FOUND: CircleAlert,
  ORDER_UNANSWERED: CircleAlert,
  NEW_TABLE_ORDER: Utensils,
  TABLE_ORDER_CANCELLED_BY_CUSTOMER: CircleAlert,
  TABLE_ORDER_UNANSWERED: CircleAlert,
  TABLE_CASH_ASKED: Wallet,
  TABLE_BILL_PAID: Wallet,
  TABLE_JOIN_ASKED: Utensils,
  TABLE_WAITER_CALLED: Bell,
  BOOKING_CHANGED_BY_CUSTOMER: CalendarCheck,
  BOOKING_CANCELLED_BY_CUSTOMER: CalendarX,
  BOOKING_STILL_WAITING: CalendarCheck,
  BOOKING_CONFIRMED_BY_CUSTOMER: CalendarCheck,
  BOOKING_DAY_SUMMARY: CalendarCheck,
  BOOKING_IN_ONE_HOUR: CalendarCheck,
  BOOKING_ATTENDANCE_DUE: CalendarCheck,
  SUBSCRIPTION_DUE_SOON: Wallet,
  SUBSCRIPTION_OVERDUE: CircleAlert,
  BUSINESS_APPROVED: Store,
  BUSINESS_REJECTED: CircleAlert,
  BUSINESS_SUSPENDED: CircleAlert,
  BUSINESS_REACTIVATED: Store,
  BUSINESS_DEACTIVATED: CircleAlert,
  OFFER_APPROVED: Tag,
  OFFER_REJECTED: CircleAlert,
  OFFER_PAUSED: CircleAlert,
};

type NotificationItemProps = {
  notification: VendorNotification;
  onOpen: (notification: VendorNotification) => void;
};

export function NotificationItem({ notification, onOpen }: NotificationItemProps) {
  const { title, body, href } = describeNotification(notification);
  const Icon = ICONS[notification.type] ?? Bell;

  return (
    <Link
      href={href}
      onClick={() => onOpen(notification)}
      className={cn("flex gap-3 rounded-xl p-3 transition-colors hover:bg-muted/60", !notification.read && "bg-primary/5")}
    >
      <Icon className="mt-0.5 size-5 shrink-0 text-muted-foreground" aria-hidden />
      <span className="min-w-0 flex-1">
        <span className="flex items-center gap-2">
          <span className="text-sm font-medium">{title}</span>
          {!notification.read ? <span className="size-2 rounded-full bg-primary" role="img" aria-label="Unread" /> : null}
        </span>
        {body ? <span className="block text-sm text-muted-foreground">{body}</span> : null}
        <span className="mt-0.5 block text-xs text-muted-foreground">{formatNotificationTime(notification.createdAt)}</span>
      </span>
    </Link>
  );
}
