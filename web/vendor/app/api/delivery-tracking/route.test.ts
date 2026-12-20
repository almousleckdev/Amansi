import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { POST } from "./ticket/route";
import { GET } from "./orders/[orderId]/route";

const ID = "3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f";
const context = (orderId: string) => ({ params: Promise.resolve({ orderId }) });

describe("delivery tracking BFF routes", () => {
  beforeEach(() => {
    apiFetch.mockReset();
  });

  describe("ticket", () => {
    it("asks the backend for a ticket with the vendor login", async () => {
      apiFetch.mockResolvedValue({ ticket: "abc", expiresInSeconds: 30, endpoint: "/ws" });

      const response = await POST();

      expect(response.status).toBe(200);
      expect(await response.json()).toEqual({ ticket: "abc", expiresInSeconds: 30, endpoint: "/ws" });
      expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/delivery-tracking/ws-ticket", { method: "POST" });
    });

    it("passes a backend refusal on as it is", async () => {
      apiFetch.mockRejectedValue(new ApiError({ status: 403, detail: "no permission", code: "AUTHORIZATION_DENIED" }));

      const response = await POST();

      expect(response.status).toBe(403);
      expect(await response.json()).toMatchObject({ status: 403, code: "AUTHORIZATION_DENIED" });
    });

    it("answers a generic error for an unexpected failure", async () => {
      apiFetch.mockRejectedValue(new Error("boom"));

      const response = await POST();

      expect(response.status).toBe(500);
      expect(JSON.stringify(await response.json())).not.toContain("boom");
    });
  });

  describe("order tracking", () => {
    it("forwards the order to the backend", async () => {
      apiFetch.mockResolvedValue({ deliveryId: "d-1" });

      const response = await GET(new Request(`http://localhost/api/delivery-tracking/orders/${ID}`), context(ID));

      expect(response.status).toBe(200);
      expect(await response.json()).toEqual({ deliveryId: "d-1" });
      expect(apiFetch).toHaveBeenCalledWith(`/api/v1/vendor/delivery-tracking/orders/${ID}`, { method: "GET" });
    });

    it.each(["not-a-uuid", "../orders", `${ID}/extra`, ""])("does not call the backend for %j", async (orderId) => {
      const response = await GET(new Request("http://localhost/api/delivery-tracking/orders/x"), context(orderId));

      expect(response.status).toBe(404);
      expect(apiFetch).not.toHaveBeenCalled();
    });

    it("tells the panel when there is nothing to follow", async () => {
      apiFetch.mockRejectedValue(new ApiError({ status: 404, detail: "delivery not found" }));

      const response = await GET(new Request(`http://localhost/api/delivery-tracking/orders/${ID}`), context(ID));

      expect(response.status).toBe(404);
    });
  });
});
