import { describe, expect, it } from "vitest";
import { applyTrackingEvent } from "./apply-tracking-event";
import type { LiveTrackingState } from "./live-tracking-state";

const start: LiveTrackingState = { status: "ASSIGNED", position: null, ended: null };

const at = (seconds: number, latitude: number) =>
  ({
    type: "POSITION",
    deliveryId: "d-1",
    latitude,
    longitude: -8,
    accuracyMeters: 5,
    recordedAt: `2026-10-18T10:00:${String(seconds).padStart(2, "0")}Z`,
  }) as const;

describe("applyTrackingEvent", () => {
  it("takes the first position", () => {
    const next = applyTrackingEvent(start, at(4, 12.65));

    expect(next.position).toEqual({ latitude: 12.65, longitude: -8, recordedAt: "2026-10-18T10:00:04Z" });
  });

  it("follows each newer position", () => {
    const first = applyTrackingEvent(start, at(4, 12.65));

    expect(applyTrackingEvent(first, at(8, 12.66)).position?.latitude).toBe(12.66);
  });

  it("never moves back to an older position", () => {
    const newest = applyTrackingEvent(start, at(8, 12.66));

    expect(applyTrackingEvent(newest, at(4, 12.65))).toBe(newest);
  });

  it("ignores a position with the same time as the one it already has", () => {
    const newest = applyTrackingEvent(start, at(8, 12.66));

    expect(applyTrackingEvent(newest, at(8, 12.7))).toBe(newest);
  });

  it("takes a new status", () => {
    expect(applyTrackingEvent(start, { type: "STATUS", deliveryId: "d-1", status: "PICKED_UP" }).status).toBe("PICKED_UP");
  });

  it("returns the same state for a status it already has", () => {
    expect(applyTrackingEvent(start, { type: "STATUS", deliveryId: "d-1", status: "ASSIGNED" })).toBe(start);
  });

  it("remembers how the delivery ended and keeps the last position", () => {
    const moving = applyTrackingEvent(start, at(4, 12.65));

    const ended = applyTrackingEvent(moving, { type: "ENDED", deliveryId: "d-1", reason: "DELIVERED" });

    expect(ended.ended).toBe("DELIVERED");
    expect(ended.position?.latitude).toBe(12.65);
  });

  it("does not change the state it was given", () => {
    const frozen = Object.freeze({ ...start });

    expect(() => applyTrackingEvent(frozen, at(4, 12.65))).not.toThrow();
    expect(frozen.position).toBeNull();
  });
});
