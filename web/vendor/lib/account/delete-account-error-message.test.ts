import { describe, expect, it } from "vitest";
import { ApiError } from "@/types/api-error";
import { deleteAccountErrorMessage } from "./delete-account-error-message";

describe("deleteAccountErrorMessage", () => {
  it("explains that orders in progress block closing the business", () => {
    const error = new ApiError({ status: 409, code: "ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS", detail: "blocked" });
    expect(deleteAccountErrorMessage(error)).toContain("orders are still in progress");
  });

  it("explains that open bookings block closing the business", () => {
    const error = new ApiError({ status: 409, code: "ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS", detail: "blocked" });
    expect(deleteAccountErrorMessage(error)).toContain("table bookings");
  });

  it("explains that a wrong password did not delete the account", () => {
    const error = new ApiError({ status: 422, code: "PASSWORD_CONFIRMATION_FAILED", detail: "the password is incorrect" });
    expect(deleteAccountErrorMessage(error)).toContain("password is incorrect");
  });

  it("falls back to the server message for any other API error", () => {
    expect(deleteAccountErrorMessage(new ApiError({ status: 500, detail: "Boom" }))).toBe("Boom");
  });

  it("falls back to a generic message for anything else", () => {
    expect(deleteAccountErrorMessage(new Error("network"))).toBe("Could not delete the account.");
  });
});
