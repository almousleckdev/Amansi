import { useCallback, useEffect, useRef, useState } from "react";
import type { ChatRecording } from "@/lib/chat/chat-recording";
import { pausePlaying } from "@/lib/chat/play-exclusively";
import { LONGEST_VOICE_MS } from "@/lib/chat/voice-limits";
import { VoiceRecorder } from "@/lib/chat/voice-recorder";

const TICK_MS = 200;

export function useVoiceRecorder() {
  const [elapsedMs, setElapsedMs] = useState<number | null>(null);
  const recorder = useRef<VoiceRecorder | null>(null);
  const timer = useRef<ReturnType<typeof setInterval> | undefined>(undefined);
  const starting = useRef(false);
  const mounted = useRef(true);

  const release = useCallback((): VoiceRecorder | null => {
    const current = recorder.current;
    recorder.current = null;
    clearInterval(timer.current);
    return current;
  }, []);

  useEffect(() => {
    mounted.current = true;
    return () => {
      mounted.current = false;
      release()?.stop();
    };
  }, [release]);

  const start = useCallback(async () => {
    if (recorder.current || starting.current) return;
    starting.current = true;
    pausePlaying();
    try {
      const started = await VoiceRecorder.start();
      if (!mounted.current) {
        started.stop();
        return;
      }
      recorder.current = started;
      setElapsedMs(0);
      timer.current = setInterval(() => {
        const elapsed = started.elapsedMs();
        setElapsedMs(elapsed);
        if (elapsed >= LONGEST_VOICE_MS) {
          started.stop();
          clearInterval(timer.current);
        }
      }, TICK_MS);
    } finally {
      starting.current = false;
    }
  }, []);

  const cancel = useCallback(() => {
    release()?.stop();
    setElapsedMs(null);
  }, [release]);

  const finish = useCallback(async (): Promise<ChatRecording | null> => {
    const current = release();
    setElapsedMs(null);
    return current ? current.finish() : null;
  }, [release]);

  return { elapsedMs, start, cancel, finish };
}
