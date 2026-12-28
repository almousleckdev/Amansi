import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";
import { ConversationList } from "./conversation-list";
import { ConversationThread } from "./conversation-thread";
import { chatConversation, chatEvent, chatMessage, supportConversation } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchConversation: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(),
  uploadChatImage: vi.fn(),
  deleteConversation: vi.fn(),
}));
const toast = vi.hoisted(() => ({ error: vi.fn() }));

vi.mock("@/lib/chat/chat-api", () => api);
vi.mock("sonner", () => ({ toast }));

let socket: FakeChatSocket;

function renderThread(history = [chatMessage({ sequence: 1, body: "Is my order ready?" }), chatMessage({ sequence: 2, mine: true, body: "Almost", status: "READ" })], conversation = chatConversation()) {
  api.fetchConversation.mockResolvedValue(conversation);
  api.fetchMessages.mockResolvedValue({ items: history, hasMore: false });
  const Wrapper = chatTestWrapper(socket);
  return render(<ConversationThread conversationId="c-1" />, { wrapper: Wrapper });
}

describe("conversation list", () => {
  const conversations = [
    supportConversation({ lastMessage: chatMessage({ sequence: 1, body: "We are on it", conversationId: "support" }), lastMessageAt: "2026-10-08T11:00:00Z" }),
    chatConversation({ id: "c-1", unreadCount: 3, lastMessage: chatMessage({ sequence: 2, body: "Almost ready" }), lastMessageAt: "2026-10-08T10:00:00Z" }),
    chatConversation({
      id: "c-2",
      status: "ENDED",
      canSend: false,
      orderReference: "AMS-9",
      counterpart: { role: "RIDER", displayName: "Moussa", avatarUrl: null, online: true },
      lastMessage: chatMessage({ sequence: 3, mine: true, body: "Thanks" }),
      lastMessageAt: "2026-10-07T10:00:00Z",
    }),
  ];

  const onDeleted = vi.fn();

  const renderList = (selectedId: string | null = null, onSelect = vi.fn()) =>
    render(
      <ConversationList conversations={conversations} loading={false} failed={false} selectedId={selectedId} onSelect={onSelect} onDeleted={onDeleted} onRetry={vi.fn()} />,
      { wrapper: chatTestWrapper(socket) },
    );

  beforeEach(() => {
    socket = new FakeChatSocket();
    onDeleted.mockReset();
    api.deleteConversation.mockReset();
    api.deleteConversation.mockResolvedValue(undefined);
    toast.error.mockReset();
  });

  it("shows Naddina Support first with the Naddina logo", () => {
    renderList();

    const items = screen.getAllByRole("listitem");
    expect(within(items[0]).getByText("Naddina Support")).toBeInTheDocument();
    expect(within(items[0]).getByTestId("chat-support-logo")).toBeInTheDocument();
    expect(within(items[1]).getByText("Awa")).toBeInTheDocument();
  });

  it("keeps finished order chats under a collapsed Past orders row", async () => {
    renderList();

    expect(screen.getByText("Past orders (1)")).toBeInTheDocument();
    expect(screen.queryByText("Moussa")).toBeNull();

    await userEvent.click(screen.getByText("Past orders (1)"));
    expect(screen.getByText("Moussa")).toBeInTheDocument();
    expect(screen.getByText(/Ended · You: Thanks/)).toBeInTheDocument();

    await userEvent.click(screen.getByText("Past orders (1)"));
    expect(screen.queryByText("Moussa")).toBeNull();
  });

  it("shows the preview, the unread count and the order", () => {
    renderList();

    expect(screen.getByText("Almost ready")).toBeInTheDocument();
    expect(within(screen.getAllByRole("listitem")[1]).getByTestId("chat-unread-badge")).toHaveTextContent("3");
  });

  it("tells which chat is selected and reports a click", async () => {
    const onSelect = vi.fn();
    renderList("c-1", onSelect);

    await userEvent.click(screen.getByText("Past orders (1)"));
    await userEvent.click(screen.getByText("Moussa"));

    expect(onSelect).toHaveBeenCalledWith("c-2");
    expect(screen.getByText("Awa").closest("button")).toHaveAttribute("aria-current", "true");
  });

  it("asks for confirmation before deleting and cancelling keeps the conversation", async () => {
    renderList();

    await userEvent.click(screen.getByRole("button", { name: "Delete conversation with Awa" }));
    expect(await screen.findByText("Delete this conversation?")).toBeInTheDocument();
    await userEvent.click(screen.getByRole("button", { name: "Cancel" }));

    expect(api.deleteConversation).not.toHaveBeenCalled();
    expect(screen.getByText("Awa")).toBeInTheDocument();
  });

  it("deletes only that conversation once confirmed and tells the page", async () => {
    renderList();

    await userEvent.click(screen.getByRole("button", { name: "Delete conversation with Awa" }));
    await userEvent.click(await screen.findByRole("button", { name: "Delete" }));

    await waitFor(() => expect(api.deleteConversation).toHaveBeenCalledWith("c-1"));
    await waitFor(() => expect(onDeleted).toHaveBeenCalledWith("c-1"));
  });

  it("says so when the conversation could not be deleted", async () => {
    api.deleteConversation.mockRejectedValue(new Error("down"));
    renderList();

    await userEvent.click(screen.getByRole("button", { name: "Delete conversation with Awa" }));
    await userEvent.click(await screen.findByRole("button", { name: "Delete" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("The conversation could not be deleted. Try again."));
    expect(onDeleted).not.toHaveBeenCalled();
  });

  it("offers no delete for Naddina Support", () => {
    renderList();

    expect(screen.queryByRole("button", { name: /Delete conversation with Naddina Support/ })).toBeNull();
  });

  it("offers a retry when the list cannot be loaded", async () => {
    const onRetry = vi.fn();
    render(<ConversationList conversations={undefined} loading={false} failed selectedId={null} onSelect={vi.fn()} onDeleted={vi.fn()} onRetry={onRetry} />, { wrapper: chatTestWrapper(socket) });

    await userEvent.click(screen.getByText("Try again"));

    expect(onRetry).toHaveBeenCalled();
  });
});

describe("conversation thread", () => {
  beforeEach(() => {
    Object.values(api).forEach((mock) => mock.mockReset());
    toast.error.mockReset();
    socket = new FakeChatSocket();
    api.markConversationRead.mockResolvedValue(undefined);
    api.sendMessage.mockImplementation(async (_id: string, message: { clientMessageId: string; kind: "TEXT" | "IMAGE"; body?: string; imageId?: string }) =>
      chatMessage({ sequence: 100, mine: true, body: message.body ?? null, kind: message.kind, clientMessageId: message.clientMessageId, imageUrl: message.imageId ? "https://img.test/a.png" : null }),
    );
    api.uploadChatImage.mockResolvedValue({ imageId: "img-1", url: "https://img.test/a.png" });
    URL.createObjectURL = vi.fn(() => "blob:preview");
    URL.revokeObjectURL = vi.fn();
  });

  it("shows the messages of both sides with their status", async () => {
    renderThread();

    expect(await screen.findByText("Is my order ready?")).toBeInTheDocument();
    expect(screen.getByText("Almost")).toBeInTheDocument();
    expect(screen.getByTestId("status-read")).toBeInTheDocument();
  });

  it("separates the days", async () => {
    renderThread([chatMessage({ sequence: 1, createdAt: "2025-01-02T10:00:00Z", body: "Old" }), chatMessage({ sequence: 2, body: "New" })]);

    expect(await screen.findByText("2 January 2025")).toBeInTheDocument();
  });

  it("shows the counterpart, the order and when they are online in green", async () => {
    renderThread(undefined, chatConversation({ counterpart: { role: "CUSTOMER", displayName: "Awa", avatarUrl: null, online: true }, kind: "SUPPORT", orderReference: null }));

    expect(await screen.findByText("Awa")).toBeInTheDocument();
    expect(screen.getByTestId("chat-thread-status")).toHaveTextContent("Online");
    expect(screen.getByTestId("chat-thread-status")).toHaveClass("text-success");
    expect(screen.getByTestId("chat-online-dot")).toBeInTheDocument();
  });

  it("shows typing in green right under the profile picture and hides it afterwards", async () => {
    renderThread();
    await screen.findByText("Is my order ready?");
    expect(screen.queryByTestId("chat-typing")).toBeNull();

    act(() => socket.emit(chatEvent({ type: "TYPING", role: "CUSTOMER" })));

    const typing = screen.getByTestId("chat-typing");
    expect(typing).toHaveTextContent("typing…");
    expect(typing).toHaveClass("text-success");
    const avatarColumn = typing.parentElement!;
    expect(avatarColumn.querySelector("[data-slot='avatar']")).not.toBeNull();
    expect(avatarColumn.lastElementChild).toBe(typing);
  });

  it("sends with Enter, shows the message at once and keeps Shift+Enter for a new line", async () => {
    renderThread();
    const box = await screen.findByLabelText("Message");

    await userEvent.type(box, "On my way");
    await userEvent.keyboard("{Enter}");

    expect(await screen.findByText("On my way")).toBeInTheDocument();
    await waitFor(() => expect(screen.getAllByTestId("status-sent").length).toBeGreaterThan(0));
    expect(api.sendMessage).toHaveBeenCalledWith("c-1", expect.objectContaining({ kind: "TEXT", body: "On my way" }));
    expect(box).toHaveValue("");

    await userEvent.type(box, "line one{Shift>}{Enter}{/Shift}line two");
    expect(box).toHaveValue("line one\nline two");
    expect(api.sendMessage).toHaveBeenCalledTimes(1);
  });

  it("does not send an empty message", async () => {
    renderThread();
    await screen.findByLabelText("Message");

    expect(screen.queryByRole("button", { name: "Send" })).toBeNull();
    expect(api.sendMessage).not.toHaveBeenCalled();
  });

  it("tells the other side while you type", async () => {
    renderThread();
    const box = await screen.findByLabelText("Message");

    await userEvent.type(box, "Hi");

    expect(socket.typed).toEqual(["c-1"]);
  });

  it("lets you retry a message that failed by clicking it", async () => {
    api.sendMessage.mockRejectedValueOnce(new ApiError({ status: 0, detail: "network" }));
    renderThread();
    await userEvent.type(await screen.findByLabelText("Message"), "Hello{Enter}");

    const retry = await screen.findByText("Not sent. Click to retry");
    await userEvent.click(retry);

    await waitFor(() => expect(screen.queryByText("Not sent. Click to retry")).toBeNull());
    expect(api.sendMessage).toHaveBeenCalledTimes(2);
  });

  it("uploads and sends a photo", async () => {
    renderThread();
    await screen.findByLabelText("Message");

    fireEvent.change(screen.getByTestId("chat-file-input"), { target: { files: [new File(["x"], "a.png", { type: "image/png" })] } });

    await waitFor(() => expect(api.uploadChatImage).toHaveBeenCalledTimes(1));
    await waitFor(() => expect(api.sendMessage).toHaveBeenCalledWith("c-1", expect.objectContaining({ kind: "IMAGE", imageId: "img-1" })));
  });

  it("refuses a file that is not a photo or is too big, without sending it", async () => {
    renderThread();
    await screen.findByLabelText("Message");
    const input = screen.getByTestId("chat-file-input");

    fireEvent.change(input, { target: { files: [new File(["x"], "a.pdf", { type: "application/pdf" })] } });
    expect(toast.error).toHaveBeenLastCalledWith("Choose a JPEG, PNG or WebP photo.");

    const big = new File(["x"], "big.png", { type: "image/png" });
    Object.defineProperty(big, "size", { value: 6 * 1024 * 1024 });
    fireEvent.change(input, { target: { files: [big] } });
    expect(toast.error).toHaveBeenLastCalledWith("The photo must be 5 MB or smaller.");
    expect(api.uploadChatImage).not.toHaveBeenCalled();
  });

  it("opens a photo full size", async () => {
    renderThread([chatMessage({ sequence: 1, kind: "IMAGE", body: null, imageUrl: "https://img.test/receipt.png" })]);

    await userEvent.click(await screen.findByLabelText("Open photo"));

    const full = await screen.findByAltText("Photo sent in the chat");
    expect(full).toHaveAttribute("src", "https://img.test/receipt.png");
  });

  it("an ended chat keeps the history and shows the notice instead of the box", async () => {
    renderThread([chatMessage({ sequence: 1, body: "Thanks for the order" })], chatConversation({ status: "ENDED", canSend: false, blockedCode: "CHAT_ENDED" }));

    expect(await screen.findByText("Thanks for the order")).toBeInTheDocument();
    expect(screen.getByTestId("chat-notice")).toHaveTextContent("This order has ended. You can view the chat history.");
    expect(screen.queryByLabelText("Message")).toBeNull();
    expect(screen.queryByRole("button", { name: "Send" })).toBeNull();
    expect(screen.getByTestId("chat-thread-status")).toHaveTextContent("Ended");
  });

  it("explains that the rider has not accepted yet", async () => {
    renderThread([], chatConversation({ canSend: false, blockedCode: "CHAT_RIDER_NOT_ASSIGNED" }));

    expect(await screen.findByTestId("chat-notice")).toHaveTextContent("A rider has not accepted this order yet.");
  });

  it("closes the box while it is open when the order ends", async () => {
    renderThread();
    expect(await screen.findByLabelText("Message")).toBeInTheDocument();

    act(() => socket.emit(chatEvent({ type: "CONVERSATION_ENDED" })));

    expect(await screen.findByTestId("chat-notice")).toHaveTextContent("This order has ended. You can view the chat history.");
    expect(screen.queryByLabelText("Message")).toBeNull();
  });

  it("shows a message that arrives while the chat is open", async () => {
    renderThread();
    await screen.findByText("Is my order ready?");

    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 5, body: "Your order is ready" }) })));

    expect(await screen.findByText("Your order is ready")).toBeInTheDocument();
  });

  it("says so when the conversation cannot be loaded", async () => {
    api.fetchConversation.mockRejectedValue(new ApiError({ status: 404, detail: "not found" }));
    api.fetchMessages.mockRejectedValue(new ApiError({ status: 404, detail: "not found" }));
    render(<ConversationThread conversationId="c-1" />, { wrapper: chatTestWrapper(socket) });

    expect(await screen.findByText("We could not load this conversation.")).toBeInTheDocument();
  });

  it("names the order each group of messages is about", async () => {
    renderThread([
      chatMessage({ sequence: 1, orderReference: "AMS-1" }),
      chatMessage({ sequence: 2, mine: true, orderReference: "AMS-1" }),
      chatMessage({ sequence: 3, orderReference: "AMS-2" }),
    ], chatConversation({ orderReference: null }));

    expect(await screen.findByText("Order AMS-1")).toBeInTheDocument();
    expect(screen.getByText("Order AMS-2")).toBeInTheDocument();
    expect(screen.getAllByText(/^Order AMS-/)).toHaveLength(2);
  });

  it("invites the person to say hello in an empty chat", async () => {
    renderThread([]);

    expect(await screen.findByText("No messages yet. Say hello.")).toBeInTheDocument();
  });
});
