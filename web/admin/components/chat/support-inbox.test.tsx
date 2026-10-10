import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { chatEvent, chatMessage, supportThread } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";

const api = vi.hoisted(() => ({
  fetchSupportThreads: vi.fn(),
  fetchConversation: vi.fn(),
  fetchMessages: vi.fn(),
  sendMessage: vi.fn(),
  markConversationRead: vi.fn(),
  uploadChatImage: vi.fn(),
}));
const navigation = vi.hoisted(() => ({ replace: vi.fn(), thread: null as string | null }));
const permissions = vi.hoisted(() => ({ granted: ["SUPPORT_READ", "SUPPORT_MANAGE"] as string[] }));

vi.mock("@/lib/chat/chat-api", () => api);
vi.mock("next/navigation", () => ({
  useRouter: () => ({ replace: navigation.replace }),
  usePathname: () => "/communication/chat",
  useSearchParams: () => ({ get: () => navigation.thread }),
}));
vi.mock("@/components/providers/auth-provider", () => ({ useAuth: () => ({ can: (permission: string) => permissions.granted.includes(permission) }) }));

import { SupportInbox } from "./support-inbox";

let socket: FakeChatSocket;

const threads = [
  supportThread({ id: "t-1", unreadCount: 2, lastMessage: chatMessage({ sequence: 1, body: "Where is my order?" }), lastMessageAt: "2026-10-08T10:00:00Z" }),
  supportThread({
    id: "t-2",
    counterpart: { role: "VENDOR", displayName: "Chez Fatou", avatarUrl: null, online: true },
    lastMessage: chatMessage({ sequence: 2, mine: true, body: "We are checking" }),
    lastMessageAt: "2026-10-07T10:00:00Z",
  }),
];

function page(items = threads, number = 0, total = items.length) {
  return { items, page: number, size: 20, total };
}

describe("support inbox", () => {
  beforeEach(() => {
    Object.values(api).forEach((mock) => mock.mockReset());
    navigation.replace.mockReset();
    navigation.thread = null;
    permissions.granted = ["SUPPORT_READ", "SUPPORT_MANAGE"];
    socket = new FakeChatSocket();
    api.fetchSupportThreads.mockResolvedValue(page());
    api.fetchConversation.mockResolvedValue(threads[0]);
    api.fetchMessages.mockResolvedValue({ items: [chatMessage({ sequence: 1, body: "Where is my order?" })], hasMore: false });
    api.markConversationRead.mockResolvedValue(undefined);
  });

  it("lists who contacted support with their role, preview and unread count", async () => {
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });

    expect(await screen.findByText("Awa")).toBeInTheDocument();
    const items = screen.getAllByRole("listitem");
    expect(within(items[0]).getByText("Customer")).toBeInTheDocument();
    expect(within(items[0]).getByText("Where is my order?")).toBeInTheDocument();
    expect(within(items[0]).getByTestId("chat-unread-badge")).toHaveTextContent("2");
    expect(within(items[1]).getByText("Restaurant")).toBeInTheDocument();
    expect(within(items[1]).getByText("You: We are checking")).toBeInTheDocument();
  });

  it("opens a conversation in the address when it is chosen", async () => {
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });

    await userEvent.click(await screen.findByText("Chez Fatou"));

    expect(navigation.replace).toHaveBeenCalledWith("/communication/chat?thread=t-2");
  });

  it("asks the server for unread conversations only when filtered", async () => {
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByText("Awa");

    await userEvent.click(screen.getByRole("button", { name: "Unread" }));

    await waitFor(() => expect(api.fetchSupportThreads).toHaveBeenCalledWith({ unreadOnly: true, page: 0, size: 20 }));
  });

  it("says so when there is nothing unread", async () => {
    api.fetchSupportThreads.mockImplementation(async ({ unreadOnly }: { unreadOnly: boolean }) => (unreadOnly ? page([]) : page()));
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByText("Awa");

    await userEvent.click(screen.getByRole("button", { name: "Unread" }));

    expect(await screen.findByText("Nothing unread. You are all caught up.")).toBeInTheDocument();
  });

  it("loads the next page of conversations", async () => {
    api.fetchSupportThreads.mockImplementation(async ({ page: number }: { page: number }) =>
      number === 0 ? { items: [threads[0]], page: 0, size: 1, total: 2 } : { items: [threads[1]], page: 1, size: 1, total: 2 },
    );
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByText("Awa");
    expect(screen.queryByText("Chez Fatou")).toBeNull();

    await userEvent.click(screen.getByRole("button", { name: "Load more" }));

    expect(await screen.findByText("Chez Fatou")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Load more" })).toBeNull();
  });

  it("refreshes the list when a new message arrives", async () => {
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByText("Awa");
    const before = api.fetchSupportThreads.mock.calls.length;

    act(() => socket.emit(chatEvent({ type: "MESSAGE", conversationId: "t-2", message: chatMessage({ sequence: 9, conversationId: "t-2" }) })));

    await waitFor(() => expect(api.fetchSupportThreads.mock.calls.length).toBeGreaterThan(before));
  });

  it("offers a retry when the conversations cannot be loaded", async () => {
    api.fetchSupportThreads.mockRejectedValueOnce(new Error("down"));
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });

    await userEvent.click(await screen.findByText("Try again"));

    expect(await screen.findByText("Awa")).toBeInTheDocument();
  });

  it("lets an admin with manage permission reply as support", async () => {
    navigation.thread = "t-1";
    api.sendMessage.mockImplementation(async (_id: string, m: { clientMessageId: string; body?: string }) =>
      chatMessage({ sequence: 5, mine: true, body: m.body ?? null, clientMessageId: m.clientMessageId }),
    );
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });

    await userEvent.type(await screen.findByLabelText("Message"), "We are on it{Enter}");

    await waitFor(() => expect(api.sendMessage).toHaveBeenCalledWith("t-1", expect.objectContaining({ kind: "TEXT", body: "We are on it" })));
    expect(screen.getByTestId("chat-thread-status")).toHaveTextContent("Customer · Offline");
  });

  it("lets an admin without manage permission read but not reply", async () => {
    navigation.thread = "t-1";
    permissions.granted = ["SUPPORT_READ"];
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });

    expect(await screen.findByText("Where is my order?", { selector: "p" })).toBeInTheDocument();
    expect(screen.getByTestId("chat-notice")).toHaveTextContent("do not have permission to reply");
    expect(screen.queryByLabelText("Message")).toBeNull();
  });

  it("shows the customer typing in green under their picture", async () => {
    navigation.thread = "t-1";
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByLabelText("Message");

    act(() => socket.emit(chatEvent({ type: "TYPING", conversationId: "t-1", role: "CUSTOMER" })));

    expect(screen.getByTestId("chat-typing")).toHaveClass("text-success");
  });

  it("keeps the picture file input from accepting a document", async () => {
    navigation.thread = "t-1";
    render(<SupportInbox />, { wrapper: chatTestWrapper(socket, { selfRole: "SUPPORT" }) });
    await screen.findByLabelText("Message");

    fireEvent.change(screen.getByTestId("chat-file-input"), { target: { files: [new File(["x"], "a.pdf", { type: "application/pdf" })] } });

    expect(api.uploadChatImage).not.toHaveBeenCalled();
  });
});
