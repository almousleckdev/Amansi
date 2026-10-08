import { parsePushMessage } from "./parse-push-message";
import type { PushMessage } from "./push-message";

export function subscribeToPushMessages(onMessage: (message: PushMessage) => void): () => void {
  if (typeof navigator === "undefined" || !("serviceWorker" in navigator)) return () => undefined;
  const listener = (event: MessageEvent) => {
    const message = parsePushMessage(event.data);
    if (message !== null) onMessage(message);
  };
  navigator.serviceWorker.addEventListener("message", listener);
  return () => navigator.serviceWorker.removeEventListener("message", listener);
}
