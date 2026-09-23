import { describe, expect, it } from "vitest";
import { getBreadcrumbs } from "./nav-config";

describe("getBreadcrumbs", () => {
  it("returns a single Dashboard crumb for the dashboard route", () => {
    expect(getBreadcrumbs("/dashboard")).toEqual([{ label: "Dashboard", href: "/dashboard" }]);
  });

  it("returns a group and item crumb for a nested nav destination", () => {
    expect(getBreadcrumbs("/catalog/categories")).toEqual([
      { label: "Catalog", href: "/catalog/categories" },
      { label: "Categories", href: "/catalog/categories" },
    ]);
  });

  it("matches sub-paths of a known nav destination", () => {
    expect(getBreadcrumbs("/vendors/123")).toEqual([
      { label: "Marketplace", href: "/vendors" },
      { label: "Vendors", href: "/vendors" },
    ]);
  });

  it("falls back to Dashboard for an unknown path", () => {
    expect(getBreadcrumbs("/unknown-route")).toEqual([{ label: "Dashboard", href: "/dashboard" }]);
  });
});
