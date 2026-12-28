"use client";

import { SendHorizontal, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { formatVoiceLength } from "@/lib/chat/format-voice-length";

type RecordingBarProps = { elapsedMs: number; onDelete: () => void; onSend: () => void };

export function RecordingBar({ elapsedMs, onDelete, onSend }: RecordingBarProps) {
  return (
    <div className="flex items-center gap-3 border-t bg-background p-3">
      <Button type="button" variant="ghost" size="icon" aria-label="Delete the recording" onClick={onDelete}>
        <Trash2 className="text-destructive" />
      </Button>
      <span className="size-2 animate-pulse rounded-full bg-destructive" aria-hidden />
      <span className="flex-1 text-sm tabular-nums" role="timer" aria-label="Recording">
        {formatVoiceLength(elapsedMs)}
      </span>
      <Button type="button" size="icon" aria-label="Send" onClick={onSend}>
        <SendHorizontal />
      </Button>
    </div>
  );
}
