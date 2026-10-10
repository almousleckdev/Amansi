"use client";

import { Controller, useWatch } from "react-hook-form";
import { BUSINESS_TYPES } from "@/lib/apply/vendor/business-types";
import { PhoneField } from "../shared/phone-field";
import { SelectField } from "../shared/select-field";
import { TextField } from "../shared/text-field";
import { BusinessCategoryPicker } from "./business-category-picker";
import type { VendorStepProps } from "./vendor-step-props";

export function VendorBusinessStep({ copy, form }: VendorStepProps) {
  const { register, control, setValue, formState } = form;
  const { errors } = formState;
  const { vendor, businessTypes, verify } = copy;
  const businessType = useWatch({ control, name: "businessType" });
  const primaryCategoryId = useWatch({ control, name: "primaryCategoryId" });
  const categoryIds = useWatch({ control, name: "categoryIds" });
  const suggestedCategories = useWatch({ control, name: "suggestedCategories" });

  return (
    <section className="space-y-6">
      <div className="grid gap-5 sm:grid-cols-2">
        <TextField id="legalName" label={vendor.business.legalName} error={errors.legalName?.message} {...register("legalName")} />
        <TextField id="displayName" label={vendor.business.displayName} error={errors.displayName?.message} {...register("displayName")} />
        <Controller
          control={control}
          name="businessPhoneNumber"
          render={({ field }) => (
            <PhoneField
              id="businessPhoneNumber"
              label={vendor.business.phone}
              placeholder={verify.phoneHint}
              value={field.value ?? ""}
              error={errors.businessPhoneNumber?.message}
              onChange={field.onChange}
              onBlur={field.onBlur}
            />
          )}
        />
        <TextField id="businessEmail" type="email" autoComplete="email" label={vendor.business.email} error={errors.businessEmail?.message} {...register("businessEmail")} />
      </div>
      <SelectField
        id="businessType"
        label={vendor.business.type}
        placeholder={vendor.business.selectType}
        options={BUSINESS_TYPES.map((type) => ({ value: type, label: businessTypes[type] }))}
        error={errors.businessType?.message}
        {...register("businessType")}
      />
      <BusinessCategoryPicker
        copy={vendor.categories}
        businessType={businessType}
        businessTypeLabel={businessType ? businessTypes[businessType] : undefined}
        primaryCategoryId={primaryCategoryId}
        primaryError={errors.primaryCategoryId ? vendor.categories.primaryRequired : undefined}
        additionalIds={categoryIds ?? []}
        suggestions={suggestedCategories ?? []}
        onPrimaryChange={(id) => setValue("primaryCategoryId", id, { shouldValidate: true })}
        onAdditionalIdsChange={(ids) => setValue("categoryIds", ids)}
        onSuggestionsChange={(names) => setValue("suggestedCategories", names)}
      />
    </section>
  );
}
