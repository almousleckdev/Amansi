import { describe, expect, it } from "vitest";
import { ApiError } from "@/types/api-error";
import type { ProblemDetail } from "@/types/problem-detail";
import { apiErrorResponse } from "./route-helpers";

function failure(problem: Omit<Partial<ProblemDetail>, "status"> & { status: unknown }): ApiError {
  return new ApiError(problem as ProblemDetail);
}

describe("apiErrorResponse", () => {
  it("passes a normal API error through with its status, message and code", async () => {
    const response = apiErrorResponse(failure({ status: 409, detail: "the delivery changed", code: "DELIVERY_STATE_CONFLICT" }));

    expect(response.status).toBe(409);
    expect(await response.json()).toMatchObject({ status: 409, detail: "the delivery changed", code: "DELIVERY_STATE_CONFLICT" });
  });

  it("never crashes when the error body carried something other than a status number", async () => {
    const response = apiErrorResponse(failure({ status: "UNASSIGNED", detail: "this delivery cannot be dispatched again" }));

    expect(response.status).toBe(500);
    expect(await response.json()).toMatchObject({ status: 500, detail: "this delivery cannot be dispatched again" });
  });

  it("falls back to a generic message for anything that is not an API error", async () => {
    const response = apiErrorResponse(new Error("boom"));

    expect(response.status).toBe(500);
    expect((await response.json()).detail).toBe("Something went wrong. Please try again.");
  });
});
