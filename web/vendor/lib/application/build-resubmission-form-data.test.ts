import { describe, expect, it } from "vitest";
import type { ResubmissionFormValues } from "@/lib/validation/resubmission-form-values";
import { buildResubmissionFormData } from "./build-resubmission-form-data";

const BASE: ResubmissionFormValues = {
  legalName: "Naddina SARL",
  displayName: "Naddina Grill",
  businessPhoneNumber: "+22370001111",
  businessEmail: "owner@amansigrill.ml",
  businessType: "RESTAURANT",
  primaryCategoryId: "cat-1",
  categoryIds: ["cat-2", "cat-3"],
  ownerFullName: "Ibrahim Traore",
  ownerIdDocumentType: "PASSPORT",
};

describe("buildResubmissionFormData", () => {
  it("sends every detail and each additional category", () => {
    const form = buildResubmissionFormData(BASE);

    expect(form.get("displayName")).toBe("Naddina Grill");
    expect(form.get("primaryCategoryId")).toBe("cat-1");
    expect(form.getAll("categoryIds")).toEqual(["cat-2", "cat-3"]);
  });

  it("only sends the documents the owner chose to replace", () => {
    const logo = new File(["x"], "logo.png", { type: "image/png" });

    const form = buildResubmissionFormData({ ...BASE, logo });

    expect((form.get("logo") as File).name).toBe("logo.png");
    expect(form.has("certificate")).toBe(false);
    expect(form.has("ownerIdFront")).toBe(false);
  });
});
