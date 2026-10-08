import { render, screen, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ChatHeaderButton } from "./chat-header-button";
import { chatMessage, chatEvent } from "./testing/chat-fixtures";
import { chatTestWrapper } from "./testing/chat-test-wrapper";
import { FakeChatSocket } from "./testing/fake-chat-socket";
import { act } from "react";

const api = vi.hoisted(() => ({ fetchChatUnread: vi.fn() }));

vi.mock("@/lib/chat/chat-api", () => api);
vi.mock("next/link", () => ({ default: ({ children, ...props }: React.ComponentProps<"a">) => <a {...props}>{children}</a> }));

describe("ChatHeaderButton", () => {
  let socket: FakeChatSocket;

  beforeEach(() => {
    socket = new FakeChatSocket();
    api.fetchChatUnread.mockReset();
  });

  it("links to the messages and shows how many are unread", async () => {
    api.fetchChatUnread.mockResolvedValue({ unread: 4 });

    render(<ChatHeaderButton />, { wrapper: chatTestWrapper(socket) });

    expect(await screen.findByTestId("chat-header-badge")).toHaveTextContent("4");
    expect(screen.getByRole("link", { name: "Support chat, 4 unread" })).toHaveAttribute("href", "/communication/chat");
  });

  it("shows no badge when nothing is unread", async () => {
    api.fetchChatUnread.mockResolvedValue({ unread: 0 });

    render(<ChatHeaderButton />, { wrapper: chatTestWrapper(socket) });

    await waitFor(() => expect(api.fetchChatUnread).toHaveBeenCalled());
    expect(screen.queryByTestId("chat-header-badge")).toBeNull();
    expect(screen.getByRole("link", { name: "Support chat" })).toBeInTheDocument();
  });

  it("asks again when a message from the other side arrives, but not for my own", async () => {
    api.fetchChatUnread.mockResolvedValue({ unread: 0 });
    render(<ChatHeaderButton />, { wrapper: chatTestWrapper(socket) });
    await waitFor(() => expect(api.fetchChatUnread).toHaveBeenCalledTimes(1));

    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 1, mine: true }) })));
    await new Promise((resolve) => setTimeout(resolve, 50));
    expect(api.fetchChatUnread).toHaveBeenCalledTimes(1);

    api.fetchChatUnread.mockResolvedValue({ unread: 1 });
    act(() => socket.emit(chatEvent({ type: "MESSAGE", message: chatMessage({ sequence: 2 }) })));

    expect(await screen.findByTestId("chat-header-badge")).toHaveTextContent("1");
  });
});
