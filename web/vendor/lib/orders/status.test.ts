import { describe, expect, it } from "vitest";
import {
  ACTIVE_STATUSES,
  HISTORY_STATUSES,
  actionRequiresReason,
  availableActions,
  orderStatusVariant,
} from "./status";

describe("order status helpers", () => {
  it("offers the vendor actions valid for each status", () => {
    expect(availableActions("PLACED")).toEqual(["accept", "reject"]);
    expect(availableActions("ACCEPTED")).toEqual(["prepare", "cancel"]);
    expect(availableActions("PREPARING")).toEqual(["ready"]);
    expect(availableActions("READY_FOR_PICKUP")).toEqual([]);
    expect(availableActions("DELIVERED")).toEqual([]);
    expect(availableActions("REJECTED")).toEqual([]);
    expect(availableActions("CANCELLED")).toEqual([]);
  });

  it("requires a reason only to reject or cancel", () => {
    expect(actionRequiresReason("reject")).toBe(true);
    expect(actionRequiresReason("cancel")).toBe(true);
    expect(actionRequiresReason("accept")).toBe(false);
    expect(actionRequiresReason("prepare")).toBe(false);
    expect(actionRequiresReason("ready")).toBe(false);
  });

  it("groups the statuses into active and history without overlap", () => {
    expect(ACTIVE_STATUSES).toEqual(["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"]);
    expect(HISTORY_STATUSES).toEqual(["DELIVERED", "REJECTED", "CANCELLED"]);
    expect(ACTIVE_STATUSES.filter((status) => HISTORY_STATUSES.includes(status))).toEqual([]);
  });

  it("gives every status a badge variant", () => {
    for (const status of [...ACTIVE_STATUSES, ...HISTORY_STATUSES]) {
      expect(orderStatusVariant(status)).toBeTruthy();
    }
  });
});
