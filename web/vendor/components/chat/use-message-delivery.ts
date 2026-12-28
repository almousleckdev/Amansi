import { useCallback, useEffect, useRef, type RefObject } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { ApiError } from "@/types/api-error";
import { sendMessage, uploadChatImage, uploadChatVoice } from "@/lib/chat/chat-api";
import type { ChatMessage } from "@/lib/chat/chat-message";
import { CHAT_CONVERSATIONS_KEY } from "@/lib/chat/chat-queries";
import type { ChatRecording } from "@/lib/chat/chat-recording";
import type { ChatRole } from "@/lib/chat/chat-role";
import { mergeChatMessages } from "@/lib/chat/merge-chat-messages";
import type { SendChatMessage } from "@/lib/chat/send-chat-message";
import type { ThreadState } from "./thread-state";

type Draft = Pick<ChatMessage, "kind" | "body" | "voiceDurationMs">;
type Attachment = Pick<SendChatMessage, "imageId" | "voiceId">;
type MessageDelivery = {
  conversationId: string;
  selfRole: ChatRole;
  latest: RefObject<ThreadState>;
  update: (change: (previous: ThreadState) => ThreadState) => void;
};

export function useMessageDelivery({ conversationId, selfRole, latest, update }: MessageDelivery) {
  const queryClient = useQueryClient();
  const uploaded = useRef(new Map<string, Attachment>());
  const files = useRef(new Map<string, File>());
  const previews = useRef(new Map<string, string>());

  const forget = useCallback((clientMessageId: string) => {
    uploaded.current.delete(clientMessageId);
    files.current.delete(clientMessageId);
    const preview = previews.current.get(clientMessageId);
    if (preview) URL.revokeObjectURL(preview);
    previews.current.delete(clientMessageId);
  }, []);

  useEffect(() => {
    const open = previews.current;
    return () => {
      open.forEach((preview) => URL.revokeObjectURL(preview));
      open.clear();
    };
  }, []);

  const setSendState = useCallback(
    (clientMessageId: string, sendState: ChatMessage["sendState"]) => {
      update((previous) => ({
        ...previous,
        messages: previous.messages.map((message) => (message.clientMessageId === clientMessageId ? { ...message, sendState } : message)),
      }));
    },
    [update],
  );

  const attach = useCallback(
    async (message: ChatMessage): Promise<Attachment> => {
      if (message.kind === "TEXT") return {};
      const done = uploaded.current.get(message.clientMessageId);
      if (done) return done;
      const file = files.current.get(message.clientMessageId);
      if (!file) throw new Error("the file is no longer available");
      const attachment =
        message.kind === "IMAGE"
          ? { imageId: (await uploadChatImage(conversationId, file)).imageId }
          : { voiceId: (await uploadChatVoice(conversationId, { file, durationMs: message.voiceDurationMs ?? 0 })).voiceId };
      uploaded.current.set(message.clientMessageId, attachment);
      return attachment;
    },
    [conversationId],
  );

  const deliver = useCallback(
    async (clientMessageId: string) => {
      const pending = latest.current.messages.find((message) => message.clientMessageId === clientMessageId);
      if (!pending) return;
      try {
        const attachment = await attach(pending);
        const sent = await sendMessage(conversationId, {
          clientMessageId,
          kind: pending.kind,
          ...(pending.body ? { body: pending.body } : {}),
          ...attachment,
        });
        update((previous) => ({ ...previous, messages: mergeChatMessages(previous.messages, [sent]) }));
        forget(clientMessageId);
        void queryClient.invalidateQueries({ queryKey: CHAT_CONVERSATIONS_KEY });
      } catch (failure) {
        if (failure instanceof ApiError && failure.code === "CHAT_ENDED") {
          update((previous) => ({
            ...previous,
            conversation: previous.conversation && { ...previous.conversation, status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" },
          }));
        }
        setSendState(clientMessageId, "failed");
      }
    },
    [attach, conversationId, forget, latest, queryClient, setSendState, update],
  );

  const sendNew = useCallback(
    async (draft: Draft, file?: File) => {
      if (!latest.current.conversation?.canSend) return;
      const clientMessageId = crypto.randomUUID();
      const localPreviewUrl = file ? URL.createObjectURL(file) : undefined;
      if (file && localPreviewUrl) {
        files.current.set(clientMessageId, file);
        previews.current.set(clientMessageId, localPreviewUrl);
      }
      const pending: ChatMessage = {
        ...draft,
        localPreviewUrl,
        id: clientMessageId,
        conversationId,
        sequence: null,
        senderRole: selfRole,
        mine: true,
        imageUrl: null,
        createdAt: new Date().toISOString(),
        clientMessageId,
        status: null,
        sendState: "sending",
      };
      update((previous) => ({ ...previous, messages: mergeChatMessages(previous.messages, [pending]) }));
      await deliver(clientMessageId);
    },
    [conversationId, deliver, latest, selfRole, update],
  );

  const sendText = useCallback(
    async (text: string) => {
      const body = text.trim();
      if (body) await sendNew({ kind: "TEXT", body });
    },
    [sendNew],
  );

  const sendImage = useCallback(
    (file: File) => sendNew({ kind: "IMAGE", body: null }, file),
    [sendNew],
  );

  const sendVoice = useCallback(
    ({ file, durationMs }: ChatRecording) =>
      sendNew({ kind: "VOICE", body: null, voiceDurationMs: durationMs }, file),
    [sendNew],
  );

  const retry = useCallback(
    async (clientMessageId: string) => {
      const message = latest.current.messages.find((candidate) => candidate.clientMessageId === clientMessageId);
      if (message?.sendState !== "failed") return;
      setSendState(clientMessageId, "sending");
      await deliver(clientMessageId);
    },
    [deliver, latest, setSendState],
  );

  return { sendText, sendImage, sendVoice, retry };
}
