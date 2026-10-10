import type { ChatRole } from "./chat-role";

export type ChatCounterpart = {
  role: ChatRole;
  displayName: string;
  avatarUrl: string | null;
  online: boolean;
};
