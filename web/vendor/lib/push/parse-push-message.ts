import type { PushMessage } from "./push-message";

const FALLBACK_PATH = "/";

function safePath(path: unknown): string {
  return typeof path === "string" && path.startsWith("/") && !path.startsWith("//") ? path : FALLBACK_PATH;
}

function text(value: unknown): string {
  return typeof value === "string" ? value : "";
}

export function parsePushMessage(raw: unknown): PushMessage | null {
  if (typeof raw !== "object" || raw === null) return null;
  const { source, data } = raw as { source?: unknown; data?: unknown };
  if (source !== "amansi-push" || typeof data !== "object" || data === null) return null;
  const fields = data as Record<string, unknown>;
  const title = text(fields.title);
  if (title.length === 0) return null;
  return {
    title,
    body: text(fields.body),
    path: safePath(fields.path),
    type: text(fields.type),
    notificationId: typeof fields.notificationId === "string" ? fields.notificationId : null,
  };
}
