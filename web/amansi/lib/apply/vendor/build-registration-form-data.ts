import type { VendorFormValues } from "./vendor-form-values";

export function buildRegistrationFormData(values: VendorFormValues): FormData {
  const formData = new FormData();
  formData.set("password", values.password);
  formData.set("legalName", values.legalName);
  formData.set("displayName", values.displayName);
  formData.set("businessPhoneNumber", values.businessPhoneNumber);
  formData.set("businessEmail", values.businessEmail);
  formData.set("businessType", values.businessType);
  formData.set("primaryCategoryId", values.primaryCategoryId);
  values.categoryIds.forEach((id) => formData.append("categoryIds", id));
  values.suggestedCategories.forEach((name) => formData.append("suggestedCategories", name));
  formData.set("certificate", values.certificate);
  if (values.logo) formData.set("logo", values.logo);
  formData.set("ownerFullName", values.ownerFullName);
  formData.set("ownerIdDocumentType", values.ownerIdDocumentType);
  formData.set("ownerIdFront", values.ownerIdFront);
  formData.set("ownerIdBack", values.ownerIdBack);
  return formData;
}
