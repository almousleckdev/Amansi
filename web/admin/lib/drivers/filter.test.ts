import { describe, expect, it } from "vitest";
import { activeDriverFilterCount, driverCities, driverStatusCounts, filterDrivers } from "./filter";
import { type DriverFilters } from "./driver-filters";
import type { DriverApplicationSummary } from "./driver-application-summary";

function driver(overrides: Partial<DriverApplicationSummary>): DriverApplicationSummary {
  return {
    id: "d",
    phoneNumber: "+22370000001",
    fullName: "Moussa Keita",
    city: "Bamako",
    status: "PENDING_APPROVAL",
    submitted: true,
    createdAt: "2026-09-10T09:00:00Z",
    ...overrides,
  } as DriverApplicationSummary;
}

const NONE: DriverFilters = { status: "ALL", application: "ALL", city: "ALL", registered: { from: "", to: "" }, search: "" };

const ITEMS = [
  driver({ id: "1" }),
  driver({ id: "2", fullName: null, phoneNumber: "+22370000002", city: "Ségou", submitted: false, status: "APPROVED" }),
  driver({ id: "3", fullName: "Awa Diallo", city: null, status: "DELETED" }),
];

describe("filterDrivers", () => {
  it("hides deleted drivers unless that status is chosen", () => {
    expect(filterDrivers(ITEMS, NONE).map((item) => item.id)).toEqual(["1", "2"]);
    expect(filterDrivers(ITEMS, { ...NONE, status: "DELETED" }).map((item) => item.id)).toEqual(["3"]);
  });

  it("separates submitted applications from incomplete ones", () => {
    expect(filterDrivers(ITEMS, { ...NONE, application: "INCOMPLETE" }).map((item) => item.id)).toEqual(["2"]);
  });

  it("filters by city", () => {
    expect(filterDrivers(ITEMS, { ...NONE, city: "Ségou" }).map((item) => item.id)).toEqual(["2"]);
  });

  it("searches the name and the phone number, also for drivers without a name", () => {
    expect(filterDrivers(ITEMS, { ...NONE, search: "moussa" }).map((item) => item.id)).toEqual(["1"]);
    expect(filterDrivers(ITEMS, { ...NONE, search: "0002" }).map((item) => item.id)).toEqual(["2"]);
  });
});

describe("driver helpers", () => {
  it("counts every status and all drivers that are not deleted", () => {
    expect(driverStatusCounts(ITEMS)).toEqual({ ALL: 2, PENDING_APPROVAL: 1, APPROVED: 1, DELETED: 1 });
  });

  it("lists the cities in use, sorted, without blanks", () => {
    expect(driverCities(ITEMS)).toEqual(["Bamako", "Ségou"]);
  });

  it("counts the filters that are on, the status included", () => {
    expect(activeDriverFilterCount(NONE)).toBe(0);
    expect(activeDriverFilterCount({ ...NONE, status: "APPROVED", city: "Bamako", search: "a" })).toBe(3);
  });
});
