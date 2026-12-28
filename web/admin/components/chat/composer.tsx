"use client";

import { useRef, useState } from "react";
import { ImagePlus, Mic, SendHorizontal } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import type { ChatRecording } from "@/lib/chat/chat-recording";
import { RecordingBar } from "./recording-bar";
import { useVoiceRecorder } from "./use-voice-recorder";

const ACCEPTED_TYPES = ["image/jpeg", "image/png", "image/webp"];
const MAX_IMAGE_BYTES = 5 * 1024 * 1024;

type ComposerProps = {
  onSend: (text: string) => void;
  onImage: (file: File) => void;
  onVoice: (recording: ChatRecording) => void;
  onTyping: () => void;
};

export function Composer({ onSend, onImage, onVoice, onTyping }: ComposerProps) {
  const [text, setText] = useState("");
  const fileInput = useRef<HTMLInputElement>(null);
  const voice = useVoiceRecorder();

  function send() {
    const value = text.trim();
    if (!value) return;
    onSend(value);
    setText("");
  }

  function chooseFile(file: File | undefined) {
    if (!file) return;
    if (!ACCEPTED_TYPES.includes(file.type)) {
      toast.error("Choose a JPEG, PNG or WebP photo.");
    } else if (file.size > MAX_IMAGE_BYTES) {
      toast.error("The photo must be 5 MB or smaller.");
    } else {
      onImage(file);
    }
    if (fileInput.current) fileInput.current.value = "";
  }

  async function startRecording() {
    try {
      await voice.start();
    } catch (failure) {
      const refused = failure instanceof DOMException && failure.name === "NotAllowedError";
      toast.error(refused ? "Allow the microphone in your browser to send a voice message." : "The recording could not start. Try again.");
    }
  }

  async function sendRecording() {
    const recording = await voice.finish();
    if (recording) onVoice(recording);
    else toast.error("Too short. Record for at least one second.");
  }

  if (voice.elapsedMs !== null) {
    return <RecordingBar elapsedMs={voice.elapsedMs} onDelete={voice.cancel} onSend={() => void sendRecording()} />;
  }

  return (
    <div className="flex items-end gap-2 border-t bg-background p-3">
      <input
        ref={fileInput}
        type="file"
        accept={ACCEPTED_TYPES.join(",")}
        className="hidden"
        data-testid="chat-file-input"
        onChange={(event) => chooseFile(event.target.files?.[0])}
      />
      <Button type="button" variant="ghost" size="icon" aria-label="Add a photo" onClick={() => fileInput.current?.click()}>
        <ImagePlus />
      </Button>
      <Textarea
        value={text}
        rows={1}
        placeholder="Write a message"
        aria-label="Message"
        className="max-h-32 min-h-9 resize-none"
        onChange={(event) => {
          setText(event.target.value);
          if (event.target.value.trim()) onTyping();
        }}
        onKeyDown={(event) => {
          if (event.key === "Enter" && !event.shiftKey) {
            event.preventDefault();
            send();
          }
        }}
      />
      {text.trim() ? (
        <Button type="button" size="icon" aria-label="Send" onClick={send}>
          <SendHorizontal />
        </Button>
      ) : (
        <Button type="button" size="icon" aria-label="Record a voice message" onClick={() => void startRecording()}>
          <Mic />
        </Button>
      )}
    </div>
  );
}
