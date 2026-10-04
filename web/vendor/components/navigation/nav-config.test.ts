import { describe, expect, it } from "vitest";
import { getBreadcrumbs } from "./nav-config";

describe("getBreadcrumbs", () => {
  it("returns a single Dashboard crumb for the dashboard route", () => {
    expect(getBreadcrumbs("/dashboard")).toEqual([{ label: "Dashboard", href: "/dashboard" }]);
  });

  it("returns a group and item crumb for a nested nav destination", () => {
    expect(getBreadcrumbs("/menu/products")).toEqual([
      { label: "Menu", href: "/menu/products" },
      { label: "Products", href: "/menu/products" },
    ]);
  });

  it("matches sub-paths of a known nav destination", () => {
    expect(getBreadcrumbs("/orders/all/123")).toEqual([
      { label: "Orders", href: "/orders/all" },
      { label: "All Orders", href: "/orders/all" },
    ]);
  });

  it("has a crumb for the bookings page", () => {
    expect(getBreadcrumbs("/bookings")).toEqual([
      { label: "Bookings", href: "/bookings" },
      { label: "Table Bookings", href: "/bookings" },
    ]);
  });

  it("falls back to Dashboard for an unknown path", () => {
    expect(getBreadcrumbs("/unknown-route")).toEqual([{ label: "Dashboard", href: "/dashboard" }]);
  });
});
