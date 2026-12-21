import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/lib/api/api-error";

vi.mock("@/lib/api/backend-fetch", () => ({ backendFetch: vi.fn() }));
vi.mock("server-only", () => ({}));

import { backendFetch } from "@/lib/api/backend-fetch";
import { POST } from "./route";

const valid = { senderName: "Awa", senderEmail: "awa@example.com", subject: "Hello", body: "Bonjour" };

function post(body: unknown) {
  return POST(new Request("http://localhost/api/contact", { method: "POST", body: JSON.stringify(body) }));
}

describe("POST /api/contact", () => {
  beforeEach(() => {
    vi.mocked(backendFetch).mockReset();
  });

  it("forwards a valid message to the backend and answers 202", async () => {
    vi.mocked(backendFetch).mockResolvedValue(undefined);

    const response = await post({ ...valid, website: "" });

    expect(response.status).toBe(202);
    expect(backendFetch).toHaveBeenCalledWith("/api/v1/public/contact-messages", { method: "POST", body: valid });
  });

  it("answers 202 to a filled honeypot without sending anything", async () => {
    const response = await post({ ...valid, website: "http://spam.test" });

    expect(response.status).toBe(202);
    expect(backendFetch).not.toHaveBeenCalled();
  });

  it("answers 400 to an invalid message without calling the backend", async () => {
    const response = await post({ ...valid, senderEmail: "nope" });

    expect(response.status).toBe(400);
    expect(backendFetch).not.toHaveBeenCalled();
  });

  it("answers 400 to a body that is not JSON", async () => {
    const response = await POST(new Request("http://localhost/api/contact", { method: "POST", body: "not json" }));

    expect(response.status).toBe(400);
  });

  it("passes the backend rate limit on as 429", async () => {
    vi.mocked(backendFetch).mockRejectedValue(new ApiError({ status: 429, code: "RATE_LIMITED", detail: "too many" }));

    const response = await post(valid);

    expect(response.status).toBe(429);
    expect((await response.json()).code).toBe("RATE_LIMITED");
  });

  it("passes a backend outage on as an error status", async () => {
    vi.mocked(backendFetch).mockRejectedValue(new ApiError({ status: 503, detail: "down" }));

    expect((await post(valid)).status).toBe(503);
  });
});
