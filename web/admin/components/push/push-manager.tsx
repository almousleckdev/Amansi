"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { PushPrompt } from "@/components/push/push-prompt";
import { CHAT_KEY } from "@/lib/chat/chat-queries";
import { NOTIFICATIONS_KEY } from "@/lib/notifications/queries";
import { DELIVERIES_KEY } from "@/lib/deliveries/queries";
import { rememberPromptDismissed, wasPromptDismissed } from "@/lib/push/prompt-dismissal";
import { readPushPermission } from "@/lib/push/read-push-permission";
import { subscribeToPushMessages } from "@/lib/push/subscribe-to-push-messages";
import { restorePush } from "@/lib/push/web-push";
import type { PushPermissionState } from "@/lib/push/push-permission-state";

export function PushManager() {
  const router = useRouter();
  const queryClient = useQueryClient();
  const [permission, setPermission] = useState<PushPermissionState | null>(null);
  const [dismissed, setDismissed] = useState(wasPromptDismissed);

  useEffect(() => {
    void readPushPermission().then((state) => {
      setPermission(state);
      if (state === "granted") void restorePush().catch(() => undefined);
    });
  }, []);

  useEffect(
    () =>
      subscribeToPushMessages((message) => {
        void queryClient.invalidateQueries({ queryKey: DELIVERIES_KEY });
        void queryClient.invalidateQueries({ queryKey: NOTIFICATIONS_KEY });
        void queryClient.invalidateQueries({ queryKey: CHAT_KEY });
        if (document.hasFocus()) {
          toast(message.title, {
            description: message.body,
            action: { label: "Open", onClick: () => router.push(message.path) },
          });
        }
      }),
    [queryClient, router],
  );

  if (permission !== "default" || dismissed) return null;

  return (
    <PushPrompt
      onResolved={setPermission}
      onDismiss={() => {
        rememberPromptDismissed();
        setDismissed(true);
      }}
    />
  );
}
