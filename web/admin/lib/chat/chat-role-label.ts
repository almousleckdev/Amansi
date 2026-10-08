import type { ChatRole } from "./chat-role";

const LABELS: Record<ChatRole, string> = { CUSTOMER: "Customer", VENDOR: "Restaurant", RIDER: "Rider", SUPPORT: "Support" };

export const chatRoleLabel = (role: ChatRole): string => LABELS[role];
