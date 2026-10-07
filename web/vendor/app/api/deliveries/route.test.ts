import { beforeEach, describe, expect, it, vi } from "vitest";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { GET } from "./[[...path]]/route";

const context = (path: string[]) => ({ params: Promise.resolve({ path }) });

describe("deliveries BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ items: [] });
  });

  it("forwards the list with its paging", async () => {
    const response = await GET(new Request("http://localhost/api/deliveries?page=1&size=20"), context([]));

    expect(response.status).toBe(200);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/deliveries?page=1&size=20", {
      method: "GET",
      body: undefined,
    });
  });

  it("refuses any path it does not know", async () => {
    const response = await GET(new Request("http://localhost/api/deliveries/anything"), context(["anything"]));

    expect(response.status).toBe(404);
    expect(apiFetch).not.toHaveBeenCalled();
  });
});
