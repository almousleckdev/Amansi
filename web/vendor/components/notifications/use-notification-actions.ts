"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { NOTIFICATIONS_KEY, markAllNotificationsRead, markNotificationRead } from "@/lib/notifications/queries";
import type { VendorNotification } from "@/lib/notifications/vendor-notification";

export function useNotificationActions() {
  const queryClient = useQueryClient();
  const refresh = () => queryClient.invalidateQueries({ queryKey: NOTIFICATIONS_KEY });

  const readOne = useMutation({ mutationFn: (id: string) => markNotificationRead(id), onSuccess: refresh });
  const readAll = useMutation({ mutationFn: markAllNotificationsRead, onSuccess: refresh });

  return {
    open: (notification: VendorNotification) => {
      if (!notification.read) readOne.mutate(notification.id);
    },
    readAll: () => readAll.mutate(),
    readingAll: readAll.isPending,
  };
}
