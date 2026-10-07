import type { ResubmissionFormValues } from "@/lib/validation/resubmission-form-values";

const FILE_FIELDS = ["certificate", "logo", "ownerIdFront", "ownerIdBack"] as const;

export function buildResubmissionFormData(values: ResubmissionFormValues): FormData {
  const formData = new FormData();
  formData.set("legalName", values.legalName);
  formData.set("displayName", values.displayName);
  formData.set("businessPhoneNumber", values.businessPhoneNumber);
  formData.set("businessEmail", values.businessEmail);
  formData.set("businessType", values.businessType);
  formData.set("primaryCategoryId", values.primaryCategoryId);
  values.categoryIds.forEach((id) => formData.append("categoryIds", id));
  formData.set("ownerFullName", values.ownerFullName);
  formData.set("ownerIdDocumentType", values.ownerIdDocumentType);
  for (const field of FILE_FIELDS) {
    const file = values[field];
    if (file) formData.set(field, file);
  }
  return formData;
}
