import { describe, expect, it } from "vitest";
import { subscriptionsPath } from "./queries";

describe("subscriptionsPath", () => {
  it("asks for the first page of everything by default", () => {
    expect(subscriptionsPath({ status: "ALL", search: "", page: 0 })).toBe("/api/subscriptions?page=0&size=20");
  });

  it("adds the status and a trimmed search only when chosen", () => {
    expect(subscriptionsPath({ status: "LAPSED", search: "  awa ", page: 2 })).toBe(
      "/api/subscriptions?page=2&size=20&status=LAPSED&search=awa",
    );
  });
});
