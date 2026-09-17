import { describe, expect, it } from "vitest";
import { z } from "zod";
import { EnvValidationError, loadEnv } from "./index";

describe("loadEnv", () => {
  it("returns parsed values when the schema is satisfied", () => {
    const schema = z.object({ API_BASE_URL: z.string().url() });

    const result = loadEnv(schema, { API_BASE_URL: "https://api.example.com" });

    expect(result.API_BASE_URL).toBe("https://api.example.com");
  });

  it("throws EnvValidationError when a required key is missing", () => {
    const schema = z.object({ API_BASE_URL: z.string().url(), NODE_ENV: z.string() });

    expect(() => loadEnv(schema, {})).toThrow(EnvValidationError);
  });

  it("lists every failing key in the thrown error", () => {
    const schema = z.object({ API_BASE_URL: z.string().url(), NODE_ENV: z.string() });

    try {
      loadEnv(schema, {});
      throw new Error("expected loadEnv to throw");
    } catch (error) {
      expect(error).toBeInstanceOf(EnvValidationError);
      const validationError = error as EnvValidationError;
      expect(validationError.issues.length).toBe(2);
    }
  });
});
