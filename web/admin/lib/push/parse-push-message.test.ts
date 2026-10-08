import { describe, expect, it } from "vitest";
import { parsePushMessage } from "./parse-push-message";

const message = (data: Record<string, unknown>) => ({ source: "amansi-push", data });

describe("parsePushMessage", () => {
  it("reads a push forwarded by the service worker", () => {
    expect(
      parsePushMessage(
        message({ title: "No rider found", body: "A delivery found no rider and needs your attention.", path: "/delivery/live", type: "DISPATCH_FAILED", notificationId: "n-1" }),
      ),
    ).toEqual({
      title: "No rider found",
      body: "A delivery found no rider and needs your attention.",
      path: "/delivery/live",
      type: "DISPATCH_FAILED",
      notificationId: "n-1",
    });
  });

  it("ignores messages that did not come from the push worker", () => {
    expect(parsePushMessage({ data: { title: "x" } })).toBeNull();
    expect(parsePushMessage({ source: "other", data: { title: "x" } })).toBeNull();
    expect(parsePushMessage(null)).toBeNull();
    expect(parsePushMessage("text")).toBeNull();
  });

  it("ignores a push without a title", () => {
    expect(parsePushMessage(message({ body: "no title" }))).toBeNull();
  });

  it.each(["https://evil.example/steal", "//evil.example", "orders/active", undefined, 42])(
    "never navigates to %s and falls back to the home page",
    (path) => {
      expect(parsePushMessage(message({ title: "t", path }))?.path).toBe("/");
    },
  );
});
