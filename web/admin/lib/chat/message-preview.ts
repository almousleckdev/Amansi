import type { ChatMessage } from "./chat-message";

export function messagePreview(message: ChatMessage): string {
  if (message.kind === "IMAGE") return "Photo";
  if (message.kind === "VOICE") return "Voice message";
  return message.body ?? "";
}
