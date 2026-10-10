import type { FieldPath } from "react-hook-form";
import type { VendorFormValues } from "./vendor-form-values";
import type { VendorStepKey } from "./vendor-step-key";

export const VENDOR_STEP_FIELDS: Record<VendorStepKey, FieldPath<VendorFormValues>[]> = {
  account: ["password", "confirmPassword"],
  business: ["legalName", "displayName", "businessPhoneNumber", "businessEmail", "businessType", "primaryCategoryId"],
  location: ["locationName", "address", "city", "province", "latitude", "longitude", "deliveryRadiusMeters", "openingHours"],
  owner: ["ownerFullName", "ownerIdDocumentType"],
  documents: ["certificate", "ownerIdFront", "ownerIdBack", "logo"],
  review: [],
};
