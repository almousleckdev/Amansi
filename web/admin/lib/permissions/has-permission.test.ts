import { describe, expect, it } from "vitest";
import { hasPermission } from "./has-permission";

describe("hasPermission", () => {
  it("allows access when no permission is required", () => {
    expect(hasPermission([], undefined)).toBe(true);
  });

  it("allows access when the required list is empty", () => {
    expect(hasPermission(["CATEGORY_READ"], [])).toBe(true);
  });

  it("denies access when the granted set does not include the single required permission", () => {
    expect(hasPermission(["CATEGORY_READ"], "BUSINESS_READ")).toBe(false);
  });

  it("allows access when the granted set includes the single required permission", () => {
    expect(hasPermission(["CATEGORY_READ", "BUSINESS_READ"], "BUSINESS_READ")).toBe(true);
  });

  it("allows access when the granted set includes any one of several required permissions", () => {
    expect(hasPermission(["DRIVER_READ"], ["BUSINESS_READ", "DRIVER_READ"])).toBe(true);
  });

  it("denies access when the granted set includes none of several required permissions", () => {
    expect(hasPermission(["CATEGORY_READ"], ["BUSINESS_READ", "DRIVER_READ"])).toBe(false);
  });
});
