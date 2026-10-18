import { describe, expect, it } from "vitest";
import { realtimeSocketUrl } from "./realtime-socket-url";

describe("realtimeSocketUrl", () => {
  it("turns a plain API address into a plain socket address", () => {
    expect(realtimeSocketUrl("http://localhost:8080", "/ws")).toBe("ws://localhost:8080/ws");
  });

  it("turns a secure API address into a secure socket address", () => {
    expect(realtimeSocketUrl("https://api.amansi.test", "/ws")).toBe("wss://api.amansi.test/ws");
  });

  it("does not double the slash of an address that ends with one", () => {
    expect(realtimeSocketUrl("https://api.amansi.test/", "/ws")).toBe("wss://api.amansi.test/ws");
  });
});
