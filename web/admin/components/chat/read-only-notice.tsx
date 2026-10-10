import { Info } from "lucide-react";

export function ReadOnlyNotice() {
  return (
    <div data-testid="chat-notice" className="flex items-center gap-2 border-t bg-muted px-4 py-3 text-sm text-muted-foreground">
      <Info className="size-4 shrink-0" />
      <span>You can read this conversation but you do not have permission to reply.</span>
    </div>
  );
}
