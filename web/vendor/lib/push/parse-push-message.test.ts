import { describe, expect, it } from "vitest";
import { parsePushMessage } from "./parse-push-message";

const message = (data: Record<string, unknown>) => ({ source: "amansi-push", data });

describe("parsePushMessage", () => {
  it("reads a push forwarded by the service worker", () => {
    expect(
      parsePushMessage(
        message({ title: "New order", body: "You received a new order.", path: "/orders/active", type: "NEW_ORDER", notificationId: "n-1" }),
      ),
    ).toEqual({
      title: "New order",
      body: "You received a new order.",
      path: "/orders/active",
      type: "NEW_ORDER",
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
