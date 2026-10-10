import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";

const apiFetch = vi.fn();

vi.mock("@/lib/api/server", () => ({ apiFetch: (...args: unknown[]) => apiFetch(...args) }));

import { GET as listReferrals } from "./route";
import { GET as readEvents } from "./[id]/events/route";
import { POST as rejectReferral } from "./[id]/reject/route";
import { POST as revokeInvitation } from "../referral-invitations/[id]/revoke/route";
import { GET as readPolicies } from "../referral-reward-policy/route";
import { PUT as savePolicy } from "../referral-reward-policy/[side]/route";

const context = <T extends Record<string, string>>(values: T) => ({ params: Promise.resolve(values) });
const json = (body: unknown) => ({ method: "POST", body: JSON.stringify(body), headers: { "content-type": "application/json" } });

describe("referral BFF routes", () => {
  beforeEach(() => {
    apiFetch.mockReset();
    apiFetch.mockResolvedValue({ ok: true });
  });

  it("forwards the list with only the filters it knows", async () => {
    await listReferrals(new Request("http://localhost/api/referrals?status=REWARDED&inviterCustomerId=c1&page=2&size=20&evil=1"));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referrals?status=REWARDED&inviterCustomerId=c1&page=2&size=20");
  });

  it("reads the history of one referral", async () => {
    const response = await readEvents(new Request("http://localhost/x"), context({ id: "r1" }));

    expect(response.status).toBe(200);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referrals/r1/events");
  });

  it("escapes the id so it cannot reach another route", async () => {
    await readEvents(new Request("http://localhost/x"), context({ id: "../orders" }));

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referrals/..%2Forders/events");
  });

  it("rejects a referral with a reason and answers 204", async () => {
    const response = await rejectReferral(new Request("http://localhost/x", json({ reason: "fraud" })), context({ id: "r1" }));

    expect(response.status).toBe(204);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referrals/r1/reject", { method: "POST", body: { reason: "fraud" } });
  });

  it("revokes an invitation with a reason and answers 204", async () => {
    const response = await revokeInvitation(new Request("http://localhost/x", json({ reason: "coupon site" })), context({ id: "inv1" }));

    expect(response.status).toBe(204);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referral-invitations/inv1/revoke", { method: "POST", body: { reason: "coupon site" } });
  });

  it("reads the reward policies", async () => {
    await readPolicies();

    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referral-reward-policy");
  });

  it("saves the policy of a known side", async () => {
    const body = { enabled: true, kind: "FIXED", value: 1000, validDays: 30 };

    const response = await savePolicy(new Request("http://localhost/x", { ...json(body), method: "PUT" }), context({ side: "INVITEE" }));

    expect(response.status).toBe(200);
    expect(apiFetch).toHaveBeenCalledWith("/api/v1/admin/referral-reward-policy/INVITEE", { method: "PUT", body });
  });

  it("refuses a side that does not exist without calling the backend", async () => {
    const response = await savePolicy(new Request("http://localhost/x", { ...json({}), method: "PUT" }), context({ side: "../admin" }));

    expect(response.status).toBe(404);
    expect(apiFetch).not.toHaveBeenCalled();
  });

  it("passes a backend refusal on with its status and code", async () => {
    apiFetch.mockRejectedValue(new ApiError({ status: 409, detail: "only an open referral can be rejected", code: "CONFLICT" }));

    const response = await rejectReferral(new Request("http://localhost/x", json({ reason: "late" })), context({ id: "r1" }));

    expect(response.status).toBe(409);
    expect((await response.json()).code).toBe("CONFLICT");
  });
});
