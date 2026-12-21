import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/lib/api/api-error";

vi.mock("@/lib/api/client-fetch", () => ({ clientFetch: vi.fn() }));

import { clientFetch } from "@/lib/api/client-fetch";
import { sendContactMessage } from "./send-contact-message";

const submission = { senderName: "Awa", senderEmail: "awa@example.com", subject: "Hello", body: "Bonjour" };

describe("sendContactMessage", () => {
  beforeEach(() => {
    vi.mocked(clientFetch).mockReset();
  });

  it("posts the message with the honeypot value and reports it as sent", async () => {
    vi.mocked(clientFetch).mockResolvedValue(undefined);

    expect(await sendContactMessage(submission, "")).toBe("sent");
    expect(clientFetch).toHaveBeenCalledWith("/api/contact", { method: "POST", body: { ...submission, website: "" } });
  });

  it("reports a rate limit as limited", async () => {
    vi.mocked(clientFetch).mockRejectedValue(new ApiError({ status: 429, detail: "too many" }));

    expect(await sendContactMessage(submission, "")).toBe("limited");
  });

  it("reports any other failure as failed", async () => {
    vi.mocked(clientFetch).mockRejectedValue(new ApiError({ status: 503, detail: "down" }));
    expect(await sendContactMessage(submission, "")).toBe("failed");

    vi.mocked(clientFetch).mockRejectedValue(new TypeError("network"));
    expect(await sendContactMessage(submission, "")).toBe("failed");
  });
});
