import { Info } from "lucide-react";
import { chatNoticeText } from "@/lib/chat/chat-notice-text";

export function EndedNotice({ blockedCode }: { blockedCode: string | null }) {
  return (
    <div data-testid="chat-notice" className="flex items-center gap-2 border-t bg-muted px-4 py-3 text-sm text-muted-foreground">
      <Info className="size-4 shrink-0" />
      <span>{chatNoticeText(blockedCode)}</span>
    </div>
  );
}
