import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { GET } from "./route";

describe("admin table orders BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ items: [] });
  });

  it("forwards only the means of payment, the search and the paging", async () => {
    await GET(new Request("http://localhost/api/table-orders?payment=CASH&search=AMS&page=1&size=20&businessId=other"));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/table-orders?payment=CASH&search=AMS&page=1&size=20");
  });

  it("returns the backend error with its status", async () => {
    apiFetch.mockRejectedValue(new ApiError({ status: 403, detail: "Not allowed", code: "AUTHORIZATION_DENIED" }));

    const response = await GET(new Request("http://localhost/api/table-orders"));

    expect(response.status).toBe(403);
    expect(await response.json()).toMatchObject({ code: "AUTHORIZATION_DENIED" });
  });
});
