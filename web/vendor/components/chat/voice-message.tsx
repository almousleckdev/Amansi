"use client";

import { useRef, useState } from "react";
import { Pause, Play } from "lucide-react";
import type { ChatMessage } from "@/lib/chat/chat-message";
import { formatVoiceLength } from "@/lib/chat/format-voice-length";
import { playExclusively } from "@/lib/chat/play-exclusively";

export function VoiceMessage({ message }: { message: ChatMessage }) {
  const audio = useRef<HTMLAudioElement>(null);
  const [playing, setPlaying] = useState(false);
  const [failed, setFailed] = useState(false);
  const [positionMs, setPositionMs] = useState(0);
  const source = message.voiceUrl ?? message.localPreviewUrl;
  const lengthMs = message.voiceDurationMs ?? 0;
  const played = lengthMs > 0 ? Math.min(positionMs / lengthMs, 1) : 0;

  function toggle() {
    const element = audio.current;
    if (!element) return;
    if (playing) {
      element.pause();
      return;
    }
    setFailed(false);
    if (element.error) element.load();
    playExclusively(element).catch((failure: unknown) => {
      if (!(failure instanceof DOMException && failure.name === "AbortError")) setFailed(true);
    });
  }

  return (
    <div className="flex w-56 max-w-full items-center gap-2">
      <audio
        ref={audio}
        src={source ?? undefined}
        preload="none"
        onPlay={() => setPlaying(true)}
        onPause={() => setPlaying(false)}
        onEnded={() => {
          setPlaying(false);
          setPositionMs(0);
        }}
        onTimeUpdate={(event) => setPositionMs(event.currentTarget.currentTime * 1000)}
      />
      <button
        type="button"
        aria-label={playing ? "Pause" : "Play voice message"}
        className="flex size-8 shrink-0 items-center justify-center rounded-full bg-current/15"
        disabled={!source}
        onClick={toggle}
      >
        {playing ? <Pause className="size-4" /> : <Play className="size-4" />}
      </button>
      {failed ? (
        <span className="flex-1 text-xs">Voice message unavailable</span>
      ) : (
        <span className="h-1 flex-1 overflow-hidden rounded-full bg-current/25" aria-hidden>
          <span className="block h-full rounded-full bg-current" style={{ width: `${played * 100}%` }} />
        </span>
      )}
      <span className="text-xs tabular-nums">{formatVoiceLength(positionMs > 0 ? positionMs : lengthMs)}</span>
    </div>
  );
}
