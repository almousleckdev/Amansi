import Link from "next/link";
import { Bell, CalendarCheck, CircleAlert, ShoppingBag, Star, Wallet } from "lucide-react";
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
