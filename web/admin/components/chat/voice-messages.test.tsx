import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { FakeMediaRecorder } from "./testing/fake-media-recorder";
import { chatConversation, chatMessage } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchConversation: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(async () => undefined),
  uploadChatImage: vi.fn(),
  uploadChatVoice: vi.fn(),
}));
const toast = vi.hoisted(() => Object.assign(vi.fn(), { error: vi.fn() }));

vi.mock("@/lib/chat/chat-api", () => api);
vi.mock("sonner", () => ({ toast }));

import { ConversationThread } from "./conversation-thread";

const stopTrack = vi.fn();
const askMicrophone = vi.fn();

async function open(history = [chatMessage({ sequence: 1 })]) {
  api.fetchConversation.mockResolvedValue(chatConversation());
  api.fetchMessages.mockResolvedValue({ items: history, hasMore: false });
  render(<ConversationThread conversationId="c-1" canReply />, { wrapper: chatTestWrapper(new FakeChatSocket()) });
  await screen.findByLabelText("Message");
}

async function record(milliseconds: number) {
  const now = vi.spyOn(Date, "now");
  const startedAt = new Date().getTime();
  now.mockReturnValue(startedAt);
  await userEvent.click(screen.getByRole("button", { name: "Record a voice message" }));
  await screen.findByRole("timer");
  now.mockReturnValue(startedAt + milliseconds);
}

const received = (sequence: number) =>
  chatMessage({ sequence, kind: "VOICE", body: null, voiceUrl: `https://audio.test/${sequence}.m4a`, voiceDurationMs: 14_000 });

describe("voice messages", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
    vi.clearAllMocks();
    askMicrophone.mockReset().mockResolvedValue({ getTracks: () => [{ stop: stopTrack }] });
    vi.stubGlobal("MediaRecorder", FakeMediaRecorder);
    Object.defineProperty(navigator, "mediaDevices", { configurable: true, value: { getUserMedia: askMicrophone } });
    URL.createObjectURL = vi.fn(() => "blob:voice");
    URL.revokeObjectURL = vi.fn();
    api.markConversationRead.mockResolvedValue(undefined);
    api.uploadChatVoice.mockReset().mockResolvedValue({ voiceId: "v-1", url: "https://audio.test/v-1.m4a", durationMs: 4_000 });
    api.sendMessage.mockReset().mockImplementation(async (_id: string, message: { clientMessageId: string }) =>
      chatMessage({ sequence: 9, mine: true, kind: "VOICE", body: null, voiceUrl: "https://audio.test/v-1.m4a", voiceDurationMs: 4_000, clientMessageId: message.clientMessageId }),
    );
  });

  it("records, uploads and sends a voice message, then lets the microphone go", async () => {
    await open();

    await record(4_000);
    await userEvent.click(screen.getByRole("button", { name: "Send" }));

    await waitFor(() => expect(api.sendMessage).toHaveBeenCalledWith("c-1", expect.objectContaining({ kind: "VOICE", voiceId: "v-1" })));
    const [, recording] = api.uploadChatVoice.mock.calls[0];
    expect(recording.durationMs).toBe(4_000);
    expect(recording.file.type).toBe("audio/webm");
    expect(stopTrack).toHaveBeenCalled();
    expect(await screen.findByText("0:04")).toBeInTheDocument();
    expect(URL.revokeObjectURL).toHaveBeenCalledWith("blob:voice");
  });

  it("never sends a deleted recording", async () => {
    await open();

    await record(4_000);
    await userEvent.click(screen.getByRole("button", { name: "Delete the recording" }));

    expect(screen.getByLabelText("Message")).toBeInTheDocument();
    expect(stopTrack).toHaveBeenCalled();
    expect(api.uploadChatVoice).not.toHaveBeenCalled();
  });

  it("refuses a recording shorter than a second", async () => {
    await open();

    await record(300);
    await userEvent.click(screen.getByRole("button", { name: "Send" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Too short. Record for at least one second."));
    expect(api.uploadChatVoice).not.toHaveBeenCalled();
  });

  it("explains what to do when the microphone is refused", async () => {
    askMicrophone.mockRejectedValue(new DOMException("no", "NotAllowedError"));
    await open();

    await userEvent.click(screen.getByRole("button", { name: "Record a voice message" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Allow the microphone in your browser to send a voice message."));
  });

  it("uploads once even when sending has to be retried", async () => {
    api.sendMessage.mockRejectedValueOnce(new Error("network"));
    await open();
    await record(2_000);
    await userEvent.click(screen.getByRole("button", { name: "Send" }));

    await userEvent.click(await screen.findByText("Not sent. Click to retry"));

    await waitFor(() => expect(api.sendMessage).toHaveBeenCalledTimes(2));
    expect(api.uploadChatVoice).toHaveBeenCalledTimes(1);
  });

  it("plays one voice message at a time", async () => {
    const play = vi.spyOn(HTMLMediaElement.prototype, "play").mockImplementation(async function (this: HTMLMediaElement) {
      fireEvent.play(this);
    });
    vi.spyOn(HTMLMediaElement.prototype, "pause").mockImplementation(function (this: HTMLMediaElement) {
      fireEvent.pause(this);
    });
    await open([received(1), received(2)]);

    await userEvent.click(screen.getAllByRole("button", { name: "Play voice message" })[0]);
    await userEvent.click(screen.getByRole("button", { name: "Play voice message" }));

    expect(play).toHaveBeenCalledTimes(2);
    expect(screen.getAllByRole("button", { name: "Pause" })).toHaveLength(1);
  });

  it("says so when a voice message cannot be played", async () => {
    vi.spyOn(HTMLMediaElement.prototype, "play").mockRejectedValue(new DOMException("no", "NotSupportedError"));
    await open([received(1)]);

    await act(() => userEvent.click(screen.getByRole("button", { name: "Play voice message" })));

    expect(await screen.findByText("Voice message unavailable")).toBeInTheDocument();
  });
});
