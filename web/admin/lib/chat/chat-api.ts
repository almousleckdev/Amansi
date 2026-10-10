import { clientFetch } from "@/lib/api/client";
import { ApiError } from "@/types/api-error";
import { type ProblemDetail } from "@/types/problem-detail";
import type { ChatConversation } from "./chat-conversation";
import type { ChatMessage } from "./chat-message";
import type { ChatMessagePage } from "./chat-message-page";
import type { SendChatMessage } from "./send-chat-message";
import type { ServerMessage } from "./server-message";
import type { ChatTicket } from "./chat-ticket";
import type { SupportThreadPage } from "./support-thread-page";
import type { ChatUploadedImage } from "./chat-uploaded-image";

const BASE = "/api/chat";

function withLocalFields(message: ServerMessage): ChatMessage {
  return { ...message, body: message.body ?? null, imageUrl: message.imageUrl ?? null, status: message.status ?? null, sendState: "sent" };
}

export async function fetchSupportThreads(options: { unreadOnly: boolean; page: number; size: number }): Promise<SupportThreadPage> {
  const params = new URLSearchParams({ unreadOnly: String(options.unreadOnly), page: String(options.page), size: String(options.size) });
  const page = await clientFetch<SupportThreadPage & { items: Array<ChatConversation & { lastMessage: ServerMessage | null }> }>(`${BASE}/threads?${params.toString()}`);
  return { ...page, items: page.items.map((thread) => ({ ...thread, lastMessage: thread.lastMessage ? withLocalFields(thread.lastMessage) : null })) };
}

export async function fetchConversation(conversationId: string): Promise<ChatConversation> {
  const conversation = await clientFetch<ChatConversation & { lastMessage: ServerMessage | null }>(`${BASE}/threads/${conversationId}`);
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
    `${BASE}/threads/${conversationId}/messages?${params.toString()}`,
  );
  return { items: page.items.map(withLocalFields), hasMore: page.hasMore };
}

export async function sendMessage(conversationId: string, message: SendChatMessage): Promise<ChatMessage> {
  return withLocalFields(
    await clientFetch<ServerMessage>(`${BASE}/threads/${conversationId}/messages`, { method: "POST", body: message }),
  );
}

export const markConversationRead = (conversationId: string, upToSequence: number) =>
  clientFetch<void>(`${BASE}/threads/${conversationId}/read`, { method: "POST", body: { upToSequence } });

export async function uploadChatImage(conversationId: string, file: File): Promise<ChatUploadedImage> {
  const form = new FormData();
  form.append("file", file);
  const response = await fetch(`${BASE}/threads/${conversationId}/images`, {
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

export const fetchChatUnread = () => clientFetch<{ unread: number }>(`${BASE}/unread-threads`);
