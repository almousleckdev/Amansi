import { describe, expect, it } from "vitest";
import { documentsNeededFor, formatBirthDate, GENDER_LABELS, labelFor, WORK_TYPE_LABELS } from "./presentation";

describe("rider application details", () => {
  it("shows the readable label of a stored value", () => {
    expect(labelFor(WORK_TYPE_LABELS, "PART_TIME")).toBe("Part-time");
    expect(labelFor(GENDER_LABELS, "FEMALE")).toBe("Female");
  });

  it("shows nothing for a value the rider did not give", () => {
    expect(labelFor(GENDER_LABELS, null)).toBeNull();
    expect(formatBirthDate(undefined)).toBeNull();
  });

  it("keeps the birth date on the same day in every time zone", () => {
    const expected = new Date(Date.UTC(1995, 4, 20)).toLocaleDateString(undefined, { timeZone: "UTC" });
    expect(formatBirthDate("1995-05-20")).toBe(expected);
  });

  it("asks for a registration only for a car and a licence for every motor vehicle", () => {
    expect(documentsNeededFor("BICYCLE")).toEqual({ licence: false, registration: false });
    expect(documentsNeededFor("MOTORCYCLE")).toEqual({ licence: true, registration: false });
    expect(documentsNeededFor("CAR")).toEqual({ licence: true, registration: true });
  });
});
