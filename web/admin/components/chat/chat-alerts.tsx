"use client";

import { useRouter } from "next/navigation";
import { toast } from "sonner";
import type { ChatEvent } from "@/lib/chat/chat-event";
import { isViewingConversation } from "@/lib/chat/is-viewing-conversation";
import { playChatSound } from "@/lib/chat/play-chat-sound";
import { useChatEvents } from "./use-chat-events";

type ChatAlertsProps = { openPath: string; selectedParam: string };

function describe(event: ChatEvent): string {
  const message = event.message;
  if (!message) return "";
  if (message.kind === "IMAGE") return "Sent a photo";
  if (message.kind === "VOICE") return "Sent a voice message";
  return message.body ?? "";
}

export function ChatAlerts({ openPath, selectedParam }: ChatAlertsProps) {
  const router = useRouter();

  useChatEvents((event) => {
    if (event.type !== "MESSAGE" || !event.message || event.message.mine || !event.conversationId) return;
    const conversationId = event.conversationId;
    const target = `${openPath}?${selectedParam}=${conversationId}`;
    const focused = document.hasFocus();
    const viewing = isViewingConversation(window.location.pathname, window.location.search, openPath, selectedParam, conversationId);
    if (focused && viewing) return;

    playChatSound();
    if (focused) {
      toast("New message", { description: describe(event), action: { label: "Open", onClick: () => router.push(target) } });
    } else if (typeof Notification !== "undefined" && Notification.permission === "granted") {
      const notification = new Notification("New message", { body: describe(event), tag: `chat-${conversationId}` });
      notification.onclick = () => {
        window.focus();
        router.push(target);
        notification.close();
      };
    }
  });

  return null;
}
