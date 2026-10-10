import type { UseFormReturn } from "react-hook-form";
import { openingHoursIssues } from "@/lib/apply/vendor/opening-hours-issues";
import type { VendorFormValues } from "@/lib/apply/vendor/vendor-form-values";
import type { VendorStepKey } from "@/lib/apply/vendor/vendor-step-key";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";

export function applyCrossFieldChecks(
  step: VendorStepKey,
  form: UseFormReturn<VendorFormValues>,
  messages: ApplicationCopy["validation"],
): boolean {
  const values = form.getValues();

  if (step === "account" && values.password !== values.confirmPassword) {
    form.setError("confirmPassword", { type: "custom", message: messages.passwordMismatch });
    return false;
  }

  if (step === "location") {
    const issues = openingHoursIssues(values.openingHours);
    if (issues.noOpenDay) {
      form.setError("openingHours", { type: "custom", message: messages.noOpenDay });
      return false;
    }
    if (issues.invalidDayIndexes.length > 0) {
      issues.invalidDayIndexes.forEach((index) =>
        form.setError(`openingHours.${index}.closesAt`, { type: "custom", message: messages.invalidHours }),
      );
      return false;
    }
  }
  return true;
}
