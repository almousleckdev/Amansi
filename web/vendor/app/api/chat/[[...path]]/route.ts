import { createChatProxy } from "@/lib/api/create-chat-proxy";
import { isAllowedChatRoute } from "@/lib/chat/is-allowed-chat-route";

const proxy = createChatProxy({ backendBase: "/api/v1/vendor/chat", isAllowed: isAllowedChatRoute });

export const GET = proxy.GET;
export const POST = proxy.POST;
export const DELETE = proxy.DELETE;
