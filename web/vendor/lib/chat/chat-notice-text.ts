import { CHAT_BEFORE_PICKUP_TEXT, CHAT_CANNOT_SEND_TEXT, CHAT_ENDED_TEXT, CHAT_RIDER_NOT_ASSIGNED_TEXT } from "./chat-ended-text";

export function chatNoticeText(blockedCode: string | null): string {
  if (blockedCode === "CHAT_ENDED") return CHAT_ENDED_TEXT;
  if (blockedCode === "CHAT_RIDER_NOT_ASSIGNED") return CHAT_RIDER_NOT_ASSIGNED_TEXT;
  if (blockedCode === "CHAT_BEFORE_PICKUP") return CHAT_BEFORE_PICKUP_TEXT;
  return CHAT_CANNOT_SEND_TEXT;
}
