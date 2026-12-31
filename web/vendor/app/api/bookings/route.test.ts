import { beforeEach, describe, expect, it, vi } from "vitest";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { DELETE, GET, POST, PUT } from "./[[...path]]/route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";
const BASE = "http://localhost/api/bookings";

const context = (path: string[]) => ({ params: Promise.resolve({ path }) });

describe("bookings BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ ok: true });
  });

  it("forwards the list with the view and paging", async () => {
    await GET(new Request(`${BASE}?view=REQUESTS&page=0&size=20`), context([]));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/bookings?view=REQUESTS&page=0&size=20", {
      method: "GET",
      body: undefined,
    });
  });

  it("forwards the counts and a single booking", async () => {
    await GET(new Request(`${BASE}/counts`), context(["counts"]));
    await GET(new Request(`${BASE}/${ID}`), context([ID]));

    expect(apiFetch).toHaveBeenNthCalledWith(1, "/api/v1/vendor/bookings/counts", { method: "GET", body: undefined });
    expect(apiFetch).toHaveBeenNthCalledWith(2, `/api/v1/vendor/bookings/${ID}`, { method: "GET", body: undefined });
  });

  it("forwards accept without a body", async () => {
    await POST(new Request(`${BASE}/${ID}/accept`, { method: "POST" }), context([ID, "accept"]));

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/bookings/${ID}/accept`, { method: "POST", body: undefined });
  });

  it("forwards the agenda of a day", async () => {
    await GET(new Request(`${BASE}/agenda?locationId=${ID}&date=2026-10-10`), context(["agenda"]));

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/bookings/agenda?locationId=${ID}&date=2026-10-10`, {
      method: "GET",
      body: undefined,
    });
  });

  it("forwards the chosen tables and the correction of an attendance", async () => {
    const body = { tableIds: [ID] };
    await PUT(new Request(`${BASE}/${ID}/tables`, { method: "PUT", body: JSON.stringify(body) }), context([ID, "tables"]));
    await DELETE(new Request(`${BASE}/${ID}/attendance`, { method: "DELETE" }), context([ID, "attendance"]));

    expect(apiFetch).toHaveBeenNthCalledWith(1, `/api/v1/vendor/bookings/${ID}/tables`, { method: "PUT", body });
    expect(apiFetch).toHaveBeenNthCalledWith(2, `/api/v1/vendor/bookings/${ID}/attendance`, {
      method: "DELETE",
      body: undefined,
    });
  });

  it.each(["decline", "cancel"])("forwards the reason for %s", async (action) => {
    await POST(
      new Request(`${BASE}/${ID}/${action}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ reason: "Complet" }),
      }),
      context([ID, action]),
    );

    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/bookings/${ID}/${action}`, {
      method: "POST",
      body: { reason: "Complet" },
    });
  });

  it.each([
    ["an order action", [ID, "reject"]],
    ["a non-uuid id", ["not-a-uuid"]],
    ["a parent traversal", ["..", "x"]],
  ])("returns 404 without calling the backend for %s", async (_name, path) => {
    const response = await POST(new Request(`${BASE}/${path.join("/")}`, { method: "POST" }), context(path));

    expect(response.status).toBe(404);
    expect(apiFetch).not.toHaveBeenCalled();
  });
});
