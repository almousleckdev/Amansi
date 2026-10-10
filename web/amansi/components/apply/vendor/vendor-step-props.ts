import type { UseFormReturn } from "react-hook-form";
import type { VendorFormValues } from "@/lib/apply/vendor/vendor-form-values";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";

export type VendorStepProps = {
  copy: ApplicationCopy;
  form: UseFormReturn<VendorFormValues>;
};
