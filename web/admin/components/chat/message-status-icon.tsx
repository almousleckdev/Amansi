import { Check, CheckCheck, Clock, CircleAlert } from "lucide-react";
import type { ChatMessage } from "@/lib/chat/chat-message";
import { cn } from "@/lib/utils";

export function MessageStatusIcon({ message }: { message: ChatMessage }) {
  if (message.sendState === "sending") return <Clock data-testid="status-sending" className="size-3 opacity-70" />;
  if (message.sendState === "failed") return <CircleAlert data-testid="status-failed" className="size-3 text-destructive" />;
  if (message.status === "READ") return <CheckCheck data-testid="status-read" className={cn("size-3.5 text-success")} />;
  if (message.status === "DELIVERED") return <CheckCheck data-testid="status-delivered" className="size-3.5 opacity-70" />;
  return <Check data-testid="status-sent" className="size-3 opacity-70" />;
}
