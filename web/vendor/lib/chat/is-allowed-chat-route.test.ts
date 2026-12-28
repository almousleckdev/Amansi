import { describe, expect, it } from "vitest";
import { isAllowedChatRoute } from "./is-allowed-chat-route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";

describe("isAllowedChatRoute", () => {
  it.each([
    ["POST", ["ws-ticket"]],
    ["GET", ["unread-count"]],
    ["GET", ["conversations"]],
    ["POST", ["conversations", "orders"]],
    ["GET", ["conversations", ID]],
    ["DELETE", ["conversations", ID]],
    ["GET", ["conversations", ID, "messages"]],
    ["POST", ["conversations", ID, "messages"]],
    ["POST", ["conversations", ID, "read"]],
    ["POST", ["conversations", ID, "images"]],
    ["POST", ["conversations", ID, "voice-notes"]],
  ])("allows %s %j", (method, path) => {
    expect(isAllowedChatRoute(method, path)).toBe(true);
  });

  it.each([
    ["PUT", ["conversations", ID, "messages"]],
    ["GET", ["ws-ticket"]],
    ["POST", ["unread-count"]],
    ["GET", ["conversations", "not-a-uuid"]],
    ["GET", ["conversations", ID, "secrets"]],
    ["GET", ["conversations", ID, "messages", "extra"]],
    ["GET", ["..", "admin", "users"]],
    ["GET", ["threads"]],
    ["GET", []],
  ])("refuses %s %j", (method, path) => {
    expect(isAllowedChatRoute(method, path)).toBe(false);
  });
});
