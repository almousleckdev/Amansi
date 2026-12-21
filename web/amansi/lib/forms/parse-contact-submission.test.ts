import { describe, expect, it } from "vitest";
import { CONTACT_LIMITS } from "./contact-limits";
import { parseContactSubmission } from "./parse-contact-submission";

const valid = { senderName: "Awa Traoré", senderEmail: "awa@example.com", subject: "Restaurant", body: "Bonjour" };

describe("parseContactSubmission", () => {
  it("accepts a complete message and trims the text", () => {
    expect(parseContactSubmission({ ...valid, senderName: "  Awa Traoré  " })).toEqual(valid);
  });

  it("keeps a phone number when one is given and omits it when it is empty", () => {
    expect(parseContactSubmission({ ...valid, senderPhone: "+22370000000" })?.senderPhone).toBe("+22370000000");
    expect(parseContactSubmission({ ...valid, senderPhone: "" })).not.toHaveProperty("senderPhone");
  });

  it.each(["senderName", "senderEmail", "subject", "body"])("refuses a message without %s", (field) => {
    expect(parseContactSubmission({ ...valid, [field]: " " })).toBeNull();
    expect(parseContactSubmission({ ...valid, [field]: undefined })).toBeNull();
  });

  it("refuses an invalid email address", () => {
    expect(parseContactSubmission({ ...valid, senderEmail: "not-an-email" })).toBeNull();
  });

  it("refuses values that are not text", () => {
    expect(parseContactSubmission({ ...valid, body: 42 })).toBeNull();
  });

  it("refuses a message longer than the backend accepts", () => {
    expect(parseContactSubmission({ ...valid, body: "a".repeat(CONTACT_LIMITS.body + 1) })).toBeNull();
    expect(parseContactSubmission({ ...valid, body: "a".repeat(CONTACT_LIMITS.body) })).not.toBeNull();
  });

  it("refuses a phone number that is too long", () => {
    expect(parseContactSubmission({ ...valid, senderPhone: "1".repeat(CONTACT_LIMITS.phone + 1) })).toBeNull();
  });

  it("refuses a missing body", () => {
    expect(parseContactSubmission(null)).toBeNull();
  });
});
