import { describe, expect, it } from "vitest";
import { resubmissionSchema } from "./resubmission-schema";

const VALID = {
  legalName: "Naddina SARL",
  displayName: "Naddina Grill",
  businessPhoneNumber: "+22370001111",
  businessEmail: "owner@amansigrill.ml",
  businessType: "RESTAURANT",
  primaryCategoryId: "cat-1",
  categoryIds: [],
  ownerFullName: "Ibrahim Traore",
  ownerIdDocumentType: "PASSPORT",
};

describe("resubmissionSchema", () => {
  it("accepts a correction that replaces no document", () => {
    expect(resubmissionSchema.safeParse(VALID).success).toBe(true);
  });

  it("requires the primary category", () => {
    const result = resubmissionSchema.safeParse({ ...VALID, primaryCategoryId: "" });

    expect(result.success).toBe(false);
  });

  it("validates a replacement document when one is chosen", () => {
    const tooBig = new File([new Uint8Array(11 * 1024 * 1024)], "cert.pdf", { type: "application/pdf" });

    expect(resubmissionSchema.safeParse({ ...VALID, certificate: tooBig }).success).toBe(false);
    expect(
      resubmissionSchema.safeParse({ ...VALID, certificate: new File(["x"], "cert.pdf", { type: "application/pdf" }) }).success,
    ).toBe(true);
  });

  it("refuses a replacement document of the wrong type", () => {
    const result = resubmissionSchema.safeParse({ ...VALID, ownerIdFront: new File(["x"], "id.gif", { type: "image/gif" }) });

    expect(result.success).toBe(false);
  });
});
