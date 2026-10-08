"use client";

import { useRef, useState } from "react";
import { ImagePlus, SendHorizontal } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";

const ACCEPTED_TYPES = ["image/jpeg", "image/png", "image/webp"];
const MAX_IMAGE_BYTES = 5 * 1024 * 1024;

type ComposerProps = {
  onSend: (text: string) => void;
  onImage: (file: File) => void;
  onTyping: () => void;
};

export function Composer({ onSend, onImage, onTyping }: ComposerProps) {
  const [text, setText] = useState("");
  const fileInput = useRef<HTMLInputElement>(null);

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
      <Button type="button" size="icon" aria-label="Send" disabled={!text.trim()} onClick={send}>
        <SendHorizontal />
      </Button>
    </div>
  );
}
