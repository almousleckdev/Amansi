import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { GET, POST } from "./[[...path]]/route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";
const BASE = "http://localhost/api/orders";

const context = (path: string[]) => ({ params: Promise.resolve({ path }) });

describe("orders BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ ok: true });
  });

  it("forwards the list with the incoming query string", async () => {
    const response = await GET(new Request(`${BASE}?status=PLACED&sort=oldest&page=0&size=20`), context([]));

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ ok: true });
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/orders?status=PLACED&sort=oldest&page=0&size=20", {
      method: "GET",
      body: undefined,
    });
  });

  it("forwards the counts", async () => {
    await GET(new Request(`${BASE}/counts`), context(["counts"]));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/orders/counts", { method: "GET", body: undefined });
  });

  it("forwards a single order", async () => {
    await GET(new Request(`${BASE}/${ID}`), context([ID]));

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/orders/${ID}`, { method: "GET", body: undefined });
  });

  it("forwards an action without a body", async () => {
    await POST(new Request(`${BASE}/${ID}/accept`, { method: "POST" }), context([ID, "accept"]));

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/orders/${ID}/accept`, {
      method: "POST",
      body: undefined,
    });
  });

  it.each(["reject", "cancel"])("forwards the JSON body for %s", async (action) => {
    await POST(
      new Request(`${BASE}/${ID}/${action}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ reason: "Out of stock" }),
      }),
      context([ID, action]),
    );

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/orders/${ID}/${action}`, {
      method: "POST",
      body: { reason: "Out of stock" },
    });
  });

  it.each([
    ["a parent traversal", ["..", "x"]],
    ["a non-uuid id", ["not-a-uuid"]],
    ["an unknown action", [ID, "delete"]],
    ["extra segments after an action", [ID, "accept", "extra"]],
    ["extra segments after counts", ["counts", "extra"]],
  ])("returns 404 without calling the backend for %s", async (_name, path) => {
    const response = await POST(new Request(`${BASE}/${path.join("/")}`, { method: "POST" }), context(path));

    expect(response.status).toBe(404);
    expect(apiFetch).not.toHaveBeenCalled();
  });

  it("maps an ApiError to its status and normalized body", async () => {
    apiFetch.mockRejectedValue(
      new ApiError({ status: 409, detail: "Order already answered.", code: "ORDER_CONFLICT", traceId: "trace-1" }),
    );

    const response = await POST(new Request(`${BASE}/${ID}/accept`, { method: "POST" }), context([ID, "accept"]));

    expect(response.status).toBe(409);
    expect(await response.json()).toEqual({
      status: 409,
      detail: "Order already answered.",
      code: "ORDER_CONFLICT",
      traceId: "trace-1",
    });
  });
});
