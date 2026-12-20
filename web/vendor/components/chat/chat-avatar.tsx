import { Bike, Store, User } from "lucide-react";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import type { ChatCounterpart } from "@/lib/chat/chat-counterpart";
import { cn } from "@/lib/utils";

type ChatAvatarProps = { counterpart: ChatCounterpart; size?: "default" | "lg"; showOnline?: boolean };

function Fallback({ counterpart }: { counterpart: ChatCounterpart }) {
  const Icon = counterpart.role === "VENDOR" ? Store : counterpart.role === "RIDER" ? Bike : User;
  return (
    <AvatarFallback>
      <Icon className="size-4 text-muted-foreground" />
    </AvatarFallback>
  );
}

export function ChatAvatar({ counterpart, size = "default", showOnline = false }: ChatAvatarProps) {
  return (
    <span className="relative inline-flex shrink-0">
      <Avatar size={size}>
        {counterpart.role === "SUPPORT" ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src="/logo/icon.png" alt="Naddina" className="size-full bg-white object-contain p-1" data-testid="chat-support-logo" />
        ) : counterpart.avatarUrl ? (
          <AvatarImage src={counterpart.avatarUrl} alt={counterpart.displayName} />
        ) : null}
        {counterpart.role === "SUPPORT" ? null : <Fallback counterpart={counterpart} />}
      </Avatar>
      {showOnline && counterpart.online ? (
        <span
          data-testid="chat-online-dot"
          className={cn("absolute right-0 bottom-0 size-2.5 rounded-full border-2 border-background bg-success")}
        />
      ) : null}
    </span>
  );
}
