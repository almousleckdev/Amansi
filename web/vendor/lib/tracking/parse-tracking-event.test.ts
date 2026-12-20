import { describe, expect, it } from "vitest";
import { parseTrackingEvent } from "./parse-tracking-event";

const position = {
  type: "POSITION",
  deliveryId: "d-1",
  latitude: 12.65,
  longitude: -8.01,
  accuracyMeters: 7.5,
  recordedAt: "2026-10-18T10:00:04Z",
};

describe("parseTrackingEvent", () => {
  it("reads a position", () => {
    expect(parseTrackingEvent(JSON.stringify({ ...position, headingDegrees: 90 }))).toEqual(position);
  });

  it("reads a position exactly as the server sends it, with microseconds in the time", () => {
    const fromTheServer =
      '{"type":"POSITION","deliveryId":"3fa30f17-4d4d-477f-be4b-e6ec1aa35c60","latitude":12.65,"longitude":-8.0029,"accuracyMeters":10.0,"recordedAt":"2026-10-17T23:54:47.029916Z"}';

    expect(parseTrackingEvent(fromTheServer)).toEqual({
      type: "POSITION",
      deliveryId: "3fa30f17-4d4d-477f-be4b-e6ec1aa35c60",
      latitude: 12.65,
      longitude: -8.0029,
      accuracyMeters: 10,
      recordedAt: "2026-10-17T23:54:47.029916Z",
    });
  });

  it("reads a status", () => {
    expect(parseTrackingEvent(JSON.stringify({ type: "STATUS", deliveryId: "d-1", status: "PICKED_UP", occurredAt: "x" }))).toEqual({
      type: "STATUS",
      deliveryId: "d-1",
      status: "PICKED_UP",
    });
  });

  it("reads every way a delivery ends", () => {
    expect(parseTrackingEvent(JSON.stringify({ type: "ENDED", deliveryId: "d-1", reason: "DELIVERED" }))).toEqual({
      type: "ENDED",
      deliveryId: "d-1",
      reason: "DELIVERED",
    });
    expect(parseTrackingEvent(JSON.stringify({ type: "ENDED", deliveryId: "d-1", reason: "CANCELLED" }))).toEqual({
      type: "ENDED",
      deliveryId: "d-1",
      reason: "CANCELLED",
    });
  });

  it.each([
    ["an unknown kind", { type: "WEATHER", deliveryId: "d-1" }],
    ["an unknown status", { type: "STATUS", deliveryId: "d-1", status: "TELEPORTING" }],
    ["an unknown end reason", { type: "ENDED", deliveryId: "d-1", reason: "LOST" }],
    ["a missing delivery", { ...position, deliveryId: undefined }],
    ["a delivery that is not text", { ...position, deliveryId: 7 }],
    ["a latitude that is not a number", { ...position, latitude: "north" }],
    ["a missing longitude", { ...position, longitude: undefined }],
    ["an accuracy that is not a number", { ...position, accuracyMeters: null }],
    ["a time that is not a date", { ...position, recordedAt: "yesterday" }],
    ["a missing time", { ...position, recordedAt: undefined }],
  ])("ignores %s", (_name, body) => {
    expect(parseTrackingEvent(JSON.stringify(body))).toBeNull();
  });

  it.each(["not json", "", "[1,2]", "\"text\"", "null", "7"])("ignores %j, which is not an event", (body) => {
    expect(parseTrackingEvent(body)).toBeNull();
  });
});
