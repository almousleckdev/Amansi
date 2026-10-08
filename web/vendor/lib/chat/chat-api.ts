import { clientFetch } from "@/lib/api/client";
import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";
import type { ChatConversation } from "./chat-conversation";
import type { ChatMessage } from "./chat-message";
import type { ChatMessagePage } from "./chat-message-page";
import type { ChatRole } from "./chat-role";
import type { SendChatMessage } from "./send-chat-message";
import type { ServerMessage } from "./server-message";
import type { ChatTicket } from "./chat-ticket";
import type { ChatUploadedImage } from "./chat-uploaded-image";

const BASE = "/api/chat";

function withLocalFields(message: ServerMessage): ChatMessage {
  return { ...message, body: message.body ?? null, imageUrl: message.imageUrl ?? null, status: message.status ?? null, sendState: "sent" };
}

export async function fetchConversations(): Promise<ChatConversation[]> {
  const list = await clientFetch<Array<ChatConversation & { lastMessage: ServerMessage | null }>>(`${BASE}/conversations`);
  return list.map((conversation) => ({ ...conversation, lastMessage: conversation.lastMessage ? withLocalFields(conversation.lastMessage) : null }));
}

export async function fetchConversation(conversationId: string): Promise<ChatConversation> {
  const conversation = await clientFetch<ChatConversation & { lastMessage: ServerMessage | null }>(`${BASE}/conversations/${conversationId}`);
  return { ...conversation, lastMessage: conversation.lastMessage ? withLocalFields(conversation.lastMessage) : null };
}

export async function openOrderChat(orderId: string, counterpart: ChatRole): Promise<ChatConversation> {
  const conversation = await clientFetch<ChatConversation & { lastMessage: ServerMessage | null }>(`${BASE}/conversations/orders`, {
    method: "POST",
    body: { orderId, with: counterpart },
  });
  return { ...conversation, lastMessage: conversation.lastMessage ? withLocalFields(conversation.lastMessage) : null };
}

export async function fetchMessages(
  conversationId: string,
  options: { before?: number; after?: number; limit?: number } = {},
): Promise<ChatMessagePage> {
  const params = new URLSearchParams({ limit: String(options.limit ?? 30) });
  if (options.before !== undefined) params.set("before", String(options.before));
  if (options.after !== undefined) params.set("after", String(options.after));
  const page = await clientFetch<{ items: ServerMessage[]; hasMore: boolean }>(
    `${BASE}/conversations/${conversationId}/messages?${params.toString()}`,
  );
  return { items: page.items.map(withLocalFields), hasMore: page.hasMore };
}

export async function sendMessage(conversationId: string, message: SendChatMessage): Promise<ChatMessage> {
  return withLocalFields(
    await clientFetch<ServerMessage>(`${BASE}/conversations/${conversationId}/messages`, { method: "POST", body: message }),
  );
}

export const deleteConversation = (conversationId: string) =>
  clientFetch<void>(`${BASE}/conversations/${conversationId}`, { method: "DELETE" });

export const markConversationRead = (conversationId: string, upToSequence: number) =>
  clientFetch<void>(`${BASE}/conversations/${conversationId}/read`, { method: "POST", body: { upToSequence } });

export async function uploadChatImage(conversationId: string, file: File): Promise<ChatUploadedImage> {
  const form = new FormData();
  form.append("file", file);
  const response = await fetch(`${BASE}/conversations/${conversationId}/images`, {
    method: "POST",
    body: form,
    credentials: "same-origin",
  });
  if (!response.ok) {
    const problem = (await response.json().catch(() => null)) as ProblemDetail | null;
    throw new ApiError(problem ?? { status: response.status, detail: "Request failed" });
  }
  return (await response.json()) as ChatUploadedImage;
}

export const fetchChatTicket = () => clientFetch<ChatTicket>(`${BASE}/ws-ticket`, { method: "POST" });

export const fetchChatUnread = () => clientFetch<{ unread: number }>(`${BASE}/unread-count`);
