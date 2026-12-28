import { describe, expect, it } from "vitest";
import { isAllowedChatRoute } from "./is-allowed-chat-route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";

describe("isAllowedChatRoute", () => {
  it.each([
    ["POST", ["ws-ticket"]],
    ["GET", ["unread-threads"]],
    ["GET", ["threads"]],
    ["GET", ["threads", ID]],
    ["GET", ["threads", ID, "messages"]],
    ["POST", ["threads", ID, "messages"]],
    ["POST", ["threads", ID, "read"]],
    ["POST", ["threads", ID, "images"]],
    ["POST", ["threads", ID, "voice-notes"]],
  ])("allows %s %j", (method, path) => {
    expect(isAllowedChatRoute(method, path)).toBe(true);
  });

  it.each([
    ["DELETE", ["threads", ID]],
    ["PUT", ["threads", ID, "messages"]],
    ["GET", ["ws-ticket"]],
    ["POST", ["unread-threads"]],
    ["GET", ["threads", "not-a-uuid"]],
    ["GET", ["threads", ID, "secrets"]],
    ["GET", ["threads", ID, "messages", "extra"]],
    ["GET", ["..", "admin", "users"]],
    ["GET", ["conversations"]],
    ["POST", ["conversations", "orders"]],
    ["GET", ["unread-count"]],
    ["GET", []],
  ])("refuses %s %j", (method, path) => {
    expect(isAllowedChatRoute(method, path)).toBe(false);
  });
});
