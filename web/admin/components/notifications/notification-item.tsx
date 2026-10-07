"use client";

import Link from "next/link";
import { ShieldAlert } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";
import type { AdminNotification } from "@/lib/notifications/admin-notification";
import { notificationView } from "@/lib/notifications/presentation";

type NotificationItemProps = {
  notification: AdminNotification;
  onOpen: (notification: AdminNotification) => void;
};

export function NotificationItem({ notification, onOpen }: NotificationItemProps) {
  const view = notificationView(notification);

  return (
    <article
      className={cn("flex flex-col gap-3 rounded-xl border p-4", notification.read ? "bg-background" : "bg-muted/40")}
    >
      <header className="flex items-start gap-3">
        <ShieldAlert className="mt-0.5 size-5 shrink-0 text-destructive" />
        <div className="min-w-0 flex-1 space-y-1">
          <h3 className="text-sm font-semibold">{view.title}</h3>
          {view.summary ? <p className="text-sm text-muted-foreground">{view.summary}</p> : null}
        </div>
        {notification.read ? null : <Badge>New</Badge>}
      </header>

      {view.parties.length > 0 ? (
        <dl className="grid gap-2 text-sm sm:grid-cols-3">
          {view.parties.map((party) => (
            <div key={party.role} className="min-w-0">
              <dt className="text-xs uppercase tracking-wide text-muted-foreground">{party.role}</dt>
              <dd className="truncate font-medium">{party.name ?? "Unknown"}</dd>
              <dd className="truncate text-muted-foreground">
                {party.phone ? <a href={`tel:${party.phone}`}>{party.phone}</a> : "No phone"}
              </dd>
            </div>
          ))}
        </dl>
      ) : null}

      {view.places.length > 0 ? (
        <dl className="space-y-1 text-sm">
          {view.places.map((place) => (
            <div key={place.label} className="flex gap-2">
              <dt className="w-20 shrink-0 text-muted-foreground">{place.label}</dt>
              <dd className="min-w-0 flex-1">{place.value}</dd>
            </div>
          ))}
        </dl>
      ) : null}

      <footer className="flex items-center justify-between gap-2 text-xs text-muted-foreground">
        <time dateTime={notification.createdAt}>{new Date(notification.createdAt).toLocaleString()}</time>
        {view.actionHref && view.actionLabel ? (
          <Link
            href={view.actionHref}
            onClick={() => onOpen(notification)}
            className="text-sm font-medium text-primary hover:underline"
          >
            {view.actionLabel}
          </Link>
        ) : null}
      </footer>
    </article>
  );
}
