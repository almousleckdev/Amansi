import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { DELETE, GET, POST } from "./[[...path]]/route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";
const context = (path: string[]) => ({ params: Promise.resolve({ path }) });

describe("chat BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ ok: true });
  });

  it("forwards the conversation list to the vendor backend", async () => {
    const response = await GET(new Request("http://localhost/api/chat/conversations"), context(["conversations"]));

    expect(response.status).toBe(200);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/chat/conversations", { method: "GET", body: undefined });
  });

  it("forwards the paging of a history request", async () => {
    await GET(new Request(`http://localhost/api/chat/conversations/${ID}/messages?before=5&limit=30`), context(["conversations", ID, "messages"]));

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/chat/conversations/${ID}/messages?before=5&limit=30`, { method: "GET", body: undefined });
  });

  it("forwards a message body", async () => {
    const body = { clientMessageId: ID, kind: "TEXT", body: "Hello" };

    await POST(
      new Request(`http://localhost/api/chat/conversations/${ID}/messages`, { method: "POST", body: JSON.stringify(body), headers: { "content-type": "application/json" } }),
      context(["conversations", ID, "messages"]),
    );

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/chat/conversations/${ID}/messages`, { method: "POST", body });
  });

  it("forwards an image upload as a file", async () => {
    const form = new FormData();
    form.append("file", new File(["x"], "a.png", { type: "image/png" }));

    await POST(new Request(`http://localhost/api/chat/conversations/${ID}/images`, { method: "POST", body: form }), context(["conversations", ID, "images"]));

    const sent = apiFetch.mock.calls[0][1].body as FormData;
    expect(sent).toBeInstanceOf(FormData);
    expect((sent.get("file") as File).name).toBe("a.png");
  });

  it("answers 204 when the backend has nothing to say", async () => {
    apiFetch.mockResolvedValue(undefined);

    const response = await POST(
      new Request(`http://localhost/api/chat/conversations/${ID}/read`, { method: "POST", body: JSON.stringify({ upToSequence: 3 }), headers: { "content-type": "application/json" } }),
      context(["conversations", ID, "read"]),
    );

    expect(response.status).toBe(204);
  });

  it("forwards the deletion of a conversation", async () => {
    apiFetch.mockResolvedValue(undefined);

    const response = await DELETE(new Request(`http://localhost/api/chat/conversations/${ID}`, { method: "DELETE" }), context(["conversations", ID]));

    expect(response.status).toBe(204);
    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/chat/conversations/${ID}`, { method: "DELETE", body: undefined });
  });

  it("never forwards a route that is not a chat route", async () => {
    const response = await GET(new Request("http://localhost/api/chat/../admin"), context(["..", "admin"]));

    expect(response.status).toBe(404);
    expect(apiFetch).not.toHaveBeenCalled();
  });

  it("passes a backend refusal on with its status", async () => {
    apiFetch.mockRejectedValue(new ApiError({ status: 409, detail: "This order has ended. You can view the chat history.", code: "CHAT_ENDED" }));

    const response = await POST(
      new Request(`http://localhost/api/chat/conversations/${ID}/messages`, { method: "POST", body: "{}", headers: { "content-type": "application/json" } }),
      context(["conversations", ID, "messages"]),
    );

    expect(response.status).toBe(409);
    expect((await response.json()).code).toBe("CHAT_ENDED");
  });
});
