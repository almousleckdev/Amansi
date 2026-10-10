import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { DELETE, PUT } from "./route";

const BODY = { token: "browser-token", platform: "WEB", locale: "en" };

describe("push token BFF route", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue(undefined);
  });

  it("forwards the browser registration to the vendor backend", async () => {
    const response = await PUT(new Request("http://localhost/api/push-token", { method: "PUT", body: JSON.stringify(BODY) }));

    expect(response.status).toBe(204);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/devices/push-token", { method: "PUT", body: BODY });
  });

  it("forwards the removal when the staff member logs out", async () => {
    const response = await DELETE();

    expect(response.status).toBe(204);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/vendor/devices/push-token", { method: "DELETE" });
  });

  it("passes a backend refusal on with its status", async () => {
    apiFetch.mockRejectedValue(new ApiError({ status: 400, detail: "bad token" }));

    const response = await PUT(new Request("http://localhost/api/push-token", { method: "PUT", body: JSON.stringify(BODY) }));

    expect(response.status).toBe(400);
  });
});
