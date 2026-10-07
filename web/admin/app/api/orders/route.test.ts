import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { GET } from "./route";
import { GET as GET_ONE } from "./[orderId]/route";

const ORDER_ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";

describe("admin orders BFF routes", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ items: [] });
  });

  it("forwards the status, search and paging to the backend", async () => {
    const response = await GET(new Request("http://localhost/api/orders?status=PLACED,CANCELLED&search=AMS&page=1&size=20"));

    expect(response.status).toBe(200);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/orders?status=PLACED%2CCANCELLED&search=AMS&page=1&size=20");
  });

  it("does not forward parameters it does not know", async () => {
    await GET(new Request("http://localhost/api/orders?page=0&businessId=other&sort=hack"));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/orders?page=0");
  });

  it("does not forward empty parameters", async () => {
    await GET(new Request("http://localhost/api/orders?status=&search=&page=0"));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/orders?page=0");
  });

  it("returns the backend error with its status", async () => {
    apiFetch.mockRejectedValue(new ApiError({ status: 403, detail: "Not allowed", code: "AUTHORIZATION_DENIED" }));

    const response = await GET(new Request("http://localhost/api/orders"));

    expect(response.status).toBe(403);
    expect(await response.json()).toMatchObject({ status: 403, detail: "Not allowed", code: "AUTHORIZATION_DENIED" });
  });

  it("forwards a single order", async () => {
    apiFetch.mockResolvedValue({ order: { id: ORDER_ID } });

    const response = await GET_ONE(new Request(`http://localhost/api/orders/${ORDER_ID}`), {
      params: Promise.resolve({ orderId: ORDER_ID }),
    });

    expect(await response.json()).toEqual({ order: { id: ORDER_ID } });
    expect(apiFetch).toHaveBeenCalledWith(`/api/v1/admin/orders/${ORDER_ID}`);
  });

  it("encodes the order id so it cannot change the path", async () => {
    await GET_ONE(new Request("http://localhost/api/orders/x"), { params: Promise.resolve({ orderId: "../payments" }) });

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/orders/..%2Fpayments");
  });
});
