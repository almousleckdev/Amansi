import { describe, expect, it } from "vitest";
import { buildOrdersPath } from "./queries";

describe("buildOrdersPath", () => {
  it("builds the list query with statuses, sort, page and size", () => {
    expect(buildOrdersPath({ statuses: ["PLACED", "ACCEPTED"], sort: "oldest", page: 1, size: 20 })).toBe(
      "/api/orders?status=PLACED%2CACCEPTED&sort=oldest&page=1&size=20",
    );
  });

  it("omits the status filter when there are none", () => {
    expect(buildOrdersPath({ statuses: [], sort: "newest", page: 0, size: 20 })).toBe(
      "/api/orders?sort=newest&page=0&size=20",
    );
  });
});
