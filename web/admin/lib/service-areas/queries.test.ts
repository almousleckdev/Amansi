import { describe, expect, it } from "vitest";
import { formatKilometres } from "./presentation";
import { serviceAreasPath } from "./queries";

describe("serviceAreasPath", () => {
  it("sends only the filters that are on", () => {
    expect(serviceAreasPath({ status: "ALL", minRadius: "ALL", search: "", page: 0 })).toBe("/api/service-areas?page=0&size=20");
    expect(serviceAreasPath({ status: "OPEN", minRadius: "10000", search: " kalaban ", page: 1 })).toBe(
      "/api/service-areas?page=1&size=20&status=OPEN&minRadiusMeters=10000&search=kalaban",
    );
  });
});

describe("formatKilometres", () => {
  it("drops the decimals of a round distance", () => {
    expect(formatKilometres(10000)).toBe("10 km");
    expect(formatKilometres(4500)).toBe("4.5 km");
  });
});
