"use client";

import Link from "next/link";
import { MessageSquare } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useChatUnread } from "./use-chat-unread";

export function ChatHeaderButton() {
  const unread = useChatUnread();
  return (
    <Button variant="ghost" size="icon" className="relative" aria-label={unread > 0 ? `Support chat, ${unread} unread` : "Support chat"} asChild>
      <Link href="/communication/chat">
        <MessageSquare />
        {unread > 0 ? (
          <span
            data-testid="chat-header-badge"
            className="absolute -top-0.5 -right-0.5 min-w-4 rounded-full bg-destructive px-1 text-center text-[10px] font-semibold text-white"
          >
            {unread > 99 ? "99+" : unread}
          </span>
        ) : null}
      </Link>
    </Button>
  );
}
