import { describe, expect, it, vi } from "vitest";

describe("vendor env", () => {
  it("loads successfully when required variables are present", async () => {
    vi.stubEnv("NEXT_PUBLIC_API_BASE_URL", "http://localhost:8080");
    vi.stubEnv("NODE_ENV", "development");

    const { env } = await import("./env");

    expect(env.NEXT_PUBLIC_API_BASE_URL).toBe("http://localhost:8080");
  });
});
