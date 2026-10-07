"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm, useWatch } from "react-hook-form";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { BusinessCategoryPicker } from "@/components/forms/business-category-picker";
import { DocumentUploadCard } from "@/components/forms/document-upload-card";
import { ExistingDocumentLink } from "@/components/forms/existing-document-link";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { buildResubmissionFormData } from "@/lib/application/build-resubmission-form-data";
import type { VendorApplication } from "@/lib/application/vendor-application";
import { WAITING_PATH } from "@/lib/auth/constants";
import type { ResubmissionFormValues } from "@/lib/validation/resubmission-form-values";
import { resubmissionSchema } from "@/lib/validation/resubmission-schema";
import { BUSINESS_TYPES, BUSINESS_TYPE_LABELS } from "@/lib/validation/registration-schema";
import { ApiError } from "@/types/api-error";

const ID_DOCUMENT_LABELS = { NATIONAL_ID: "National ID", PASSPORT: "Passport" } as const;

function errorMessage(error: unknown): string {
  return error instanceof ApiError ? error.message : "Something went wrong. Please try again.";
}

export function ResubmitApplicationForm({ application }: { application: VendorApplication }) {
  const router = useRouter();
  const [formError, setFormError] = useState<string | null>(null);

  const {
    register,
    control,
    setValue,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ResubmissionFormValues>({
    resolver: zodResolver(resubmissionSchema),
    defaultValues: {
      legalName: application.legalName,
      displayName: application.displayName,
      businessPhoneNumber: application.businessPhoneNumber,
      businessEmail: application.businessEmail,
      businessType: application.businessType as ResubmissionFormValues["businessType"],
      primaryCategoryId: application.primaryCategoryId ?? "",
      categoryIds: application.additionalCategoryIds,
      ownerFullName: application.ownerFullName ?? "",
      ownerIdDocumentType: (application.ownerIdDocumentType ?? "NATIONAL_ID") as ResubmissionFormValues["ownerIdDocumentType"],
    },
  });
  const values = useWatch({ control });

  async function onSubmit(current: ResubmissionFormValues) {
    setFormError(null);
    try {
      const response = await fetch("/api/vendor/application", { method: "PUT", body: buildResubmissionFormData(current) });
      if (!response.ok) {
        const problem = await response.json().catch(() => null);
        throw new ApiError({ status: response.status, detail: problem?.detail ?? "Could not resubmit the application" });
      }
      router.push(WAITING_PATH);
      router.refresh();
    } catch (error) {
      setFormError(errorMessage(error));
    }
  }

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="flex flex-col gap-8" noValidate>
      <section className="flex flex-col gap-5">
        <h2 className="text-base font-semibold">Business details</h2>
        <div className="grid gap-5 sm:grid-cols-2">
          <div className="flex flex-col gap-2">
            <Label htmlFor="legalName">Legal business name</Label>
            <Input id="legalName" className="h-11" {...register("legalName")} aria-invalid={Boolean(errors.legalName)} />
            {errors.legalName ? <p className="text-sm text-destructive">{errors.legalName.message}</p> : null}
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor="displayName">Display name</Label>
            <Input id="displayName" className="h-11" {...register("displayName")} aria-invalid={Boolean(errors.displayName)} />
            {errors.displayName ? <p className="text-sm text-destructive">{errors.displayName.message}</p> : null}
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor="businessPhoneNumber">Business phone number</Label>
            <Controller
              control={control}
              name="businessPhoneNumber"
              render={({ field }) => (
                <PhoneNumberField
                  id="businessPhoneNumber"
                  className="h-11"
                  value={field.value ?? ""}
                  onChange={field.onChange}
                  onBlur={field.onBlur}
                  ariaInvalid={Boolean(errors.businessPhoneNumber)}
                />
              )}
            />
            {errors.businessPhoneNumber ? <p className="text-sm text-destructive">{errors.businessPhoneNumber.message}</p> : null}
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor="businessEmail">Business email</Label>
            <Input id="businessEmail" type="email" className="h-11" {...register("businessEmail")} aria-invalid={Boolean(errors.businessEmail)} />
            {errors.businessEmail ? <p className="text-sm text-destructive">{errors.businessEmail.message}</p> : null}
          </div>
        </div>

        <div className="flex flex-col gap-2">
          <Label htmlFor="businessType">Business type</Label>
          <Controller
            control={control}
            name="businessType"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="businessType" className="w-full data-[size=default]:h-11">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {BUSINESS_TYPES.map((type) => (
                    <SelectItem key={type} value={type}>
                      {BUSINESS_TYPE_LABELS[type]}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </div>

        <BusinessCategoryPicker
          businessType={values.businessType}
          businessTypeLabel={values.businessType ? BUSINESS_TYPE_LABELS[values.businessType] : undefined}
          primaryCategoryId={values.primaryCategoryId}
          onPrimaryCategoryChange={(id) => setValue("primaryCategoryId", id, { shouldValidate: true })}
          primaryError={errors.primaryCategoryId?.message}
          additionalIds={values.categoryIds ?? []}
          onAdditionalIdsChange={(ids) => setValue("categoryIds", ids)}
          allowSuggestions={false}
          suggestions={[]}
          onSuggestionsChange={() => undefined}
        />
      </section>

      <section className="flex flex-col gap-5">
        <h2 className="text-base font-semibold">Owner identity</h2>
        <div className="grid gap-5 sm:grid-cols-2">
          <div className="flex flex-col gap-2">
            <Label htmlFor="ownerFullName">Owner full name</Label>
            <Input id="ownerFullName" className="h-11" {...register("ownerFullName")} aria-invalid={Boolean(errors.ownerFullName)} />
            {errors.ownerFullName ? <p className="text-sm text-destructive">{errors.ownerFullName.message}</p> : null}
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor="ownerIdDocumentType">ID document type</Label>
            <Controller
              control={control}
              name="ownerIdDocumentType"
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="ownerIdDocumentType" className="w-full data-[size=default]:h-11">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {Object.entries(ID_DOCUMENT_LABELS).map(([value, label]) => (
                      <SelectItem key={value} value={value}>
                        {label}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
          </div>
        </div>
      </section>

      <section className="flex flex-col gap-5">
        <div>
          <h2 className="text-base font-semibold">Documents</h2>
          <p className="mt-1 text-sm text-muted-foreground">
            Your current files are kept. Upload a new file only for the ones you want to replace.
          </p>
        </div>
        <div className="grid gap-6 sm:grid-cols-2">
          <div className="flex flex-col gap-2">
            <ExistingDocumentLink url={application.certificateUrl} />
            <Controller
              control={control}
              name="certificate"
              render={({ field }) => (
                <DocumentUploadCard id="certificate" label="Business certificate" file={field.value} onChange={field.onChange} error={errors.certificate?.message} />
              )}
            />
          </div>
          <div className="flex flex-col gap-2">
            <ExistingDocumentLink url={application.logoUrl} />
            <Controller
              control={control}
              name="logo"
              render={({ field }) => (
                <DocumentUploadCard
                  id="logo"
                  label="Business logo"
                  file={field.value}
                  onChange={field.onChange}
                  error={errors.logo?.message}
                  accept="image/jpeg,image/png,image/webp"
                  hint="JPG, PNG or WebP · up to 10MB"
                />
              )}
            />
          </div>
          <div className="flex flex-col gap-2">
            <ExistingDocumentLink url={application.ownerIdFrontUrl} />
            <Controller
              control={control}
              name="ownerIdFront"
              render={({ field }) => (
                <DocumentUploadCard id="ownerIdFront" label="Owner ID, front" file={field.value} onChange={field.onChange} error={errors.ownerIdFront?.message} />
              )}
            />
          </div>
          <div className="flex flex-col gap-2">
            <ExistingDocumentLink url={application.ownerIdBackUrl} />
            <Controller
              control={control}
              name="ownerIdBack"
              render={({ field }) => (
                <DocumentUploadCard id="ownerIdBack" label="Owner ID, back" file={field.value} onChange={field.onChange} error={errors.ownerIdBack?.message} />
              )}
            />
          </div>
        </div>
      </section>

      {formError ? (
        <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
          {formError}
        </div>
      ) : null}

      <Button type="submit" disabled={isSubmitting} className="h-11 gap-2 text-base sm:self-end sm:px-8">
        {isSubmitting ? <Loader2 className="animate-spin" /> : null}
        Resubmit application
      </Button>
    </form>
  );
}
