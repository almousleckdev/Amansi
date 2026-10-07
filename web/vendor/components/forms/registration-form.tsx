"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm, useWatch, type FieldPath } from "react-hook-form";
import { Check, ChevronLeft, ChevronRight, Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { LocationMapPicker } from "@/components/forms/location-map-picker";
import { DocumentUploadCard } from "@/components/forms/document-upload-card";
import { OpeningHoursEditor } from "@/components/forms/opening-hours-editor";
import { BusinessCategoryPicker } from "@/components/forms/business-category-picker";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";
import { BUSINESS_TYPES, BUSINESS_TYPE_LABELS, DAY_LABELS, DEFAULT_OPENING_HOURS, INVALID_HOURS_MESSAGE, closesNextDay, NO_OPEN_DAY_MESSAGE, PASSWORD_MISMATCH_MESSAGE, openingHoursIssues, passwordsMatch, registrationSchema } from "@/lib/validation/registration-schema";
import { type RegistrationFormValues } from "@/lib/validation/registration-form-values";
import { ApiError } from "@/types/api-error";
import { cn } from "@/lib/utils";

const STEPS = [
  { key: "account", label: "Account" },
  { key: "business", label: "Business" },
  { key: "location", label: "Location" },
  { key: "owner", label: "Owner ID" },
  { key: "documents", label: "Documents" },
  { key: "review", label: "Review" },
] as const;

type StepKey = (typeof STEPS)[number]["key"];

const STEP_FIELDS: Record<StepKey, FieldPath<RegistrationFormValues>[]> = {
  account: ["password", "confirmPassword"],
  business: ["legalName", "displayName", "businessPhoneNumber", "businessEmail", "businessType", "primaryCategoryId"],
  location: ["locationName", "address", "city", "province", "latitude", "longitude", "deliveryRadiusMeters", "openingHours"],
  owner: ["ownerFullName", "ownerIdDocumentType"],
  documents: ["certificate", "ownerIdFront", "ownerIdBack", "logo"],
  review: [],
};

const ID_DOCUMENT_LABELS: Record<string, string> = {
  NATIONAL_ID: "National ID",
  PASSPORT: "Passport",
};

function StepIndicator({ currentIndex }: { currentIndex: number }) {
  return (
    <ol className="flex items-center">
      {STEPS.map((step, index) => {
        const isDone = index < currentIndex;
        const isCurrent = index === currentIndex;
        return (
          <li key={step.key} className="flex items-center">
            <span className="flex items-center gap-2">
              <span
                className={cn(
                  "flex size-7 shrink-0 items-center justify-center rounded-full border text-xs font-medium",
                  isDone && "border-primary bg-primary text-primary-foreground",
                  isCurrent && !isDone && "border-primary text-primary",
                  !isCurrent && !isDone && "border-input text-muted-foreground",
                )}
              >
                {isDone ? <Check className="size-3.5" /> : index + 1}
              </span>
              <span
                className={cn(
                  "text-sm whitespace-nowrap",
                  isCurrent ? "font-medium text-foreground" : "sr-only",
                )}
              >
                {step.label}
              </span>
            </span>
            {index < STEPS.length - 1 ? <span className="mx-2 h-px w-4 bg-border sm:w-6" /> : null}
          </li>
        );
      })}
    </ol>
  );
}

function ReviewRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-start justify-between gap-4 border-b py-2 text-sm last:border-b-0">
      <span className="text-muted-foreground">{label}</span>
      <span className="text-right font-medium">{value}</span>
    </div>
  );
}

export function RegistrationForm() {
  const router = useRouter();
  const [stepIndex, setStepIndex] = useState(0);
  const [formError, setFormError] = useState<string | null>(null);
  const [locationError, setLocationError] = useState<string | null>(null);
  const [isRetryingLocation, setIsRetryingLocation] = useState(false);
  const [addressChosenManually, setAddressChosenManually] = useState(false);

  const {
    register,
    control,
    setValue,
    setError,
    trigger,
    getValues,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<RegistrationFormValues>({
    resolver: zodResolver(registrationSchema),
    defaultValues: {
      password: "",
      confirmPassword: "",
      address: "",
      openingHours: DEFAULT_OPENING_HOURS,
      categoryIds: [],
      suggestedCategories: [],
      deliveryRadiusMeters: 3000,
      latitude: undefined,
      longitude: undefined,
    },
  });

  const currentStep = STEPS[stepIndex].key;
  const values = useWatch({ control }) as RegistrationFormValues;

  function passesCrossFieldChecks(): boolean {
    if (currentStep === "account") {
      const { password, confirmPassword } = getValues();
      if (!passwordsMatch(password, confirmPassword)) {
        setError("confirmPassword", { type: "custom", message: PASSWORD_MISMATCH_MESSAGE });
        return false;
      }
    }
    if (currentStep === "location") {
      const issues = openingHoursIssues(getValues().openingHours);
      if (issues.noOpenDay) {
        setError("openingHours", { type: "custom", message: NO_OPEN_DAY_MESSAGE });
        return false;
      }
      if (issues.invalidDayIndexes.length > 0) {
        issues.invalidDayIndexes.forEach((index) =>
          setError(`openingHours.${index}.closesAt`, { type: "custom", message: INVALID_HOURS_MESSAGE }),
        );
        return false;
      }
    }
    return true;
  }

  async function goNext() {
    const valid = await trigger(STEP_FIELDS[currentStep]);
    if (!valid || !passesCrossFieldChecks()) return;
    setStepIndex((index) => Math.min(index + 1, STEPS.length - 1));
  }

  function goBack() {
    setStepIndex((index) => Math.max(index - 1, 0));
  }

  async function submitLocation(current: RegistrationFormValues): Promise<boolean> {
    const response = await fetch("/api/vendor/locations", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        name: current.locationName,
        address: current.address,
        city: current.city,
        province: current.province,
        latitude: current.latitude,
        longitude: current.longitude,
        deliveryRadiusMeters: current.deliveryRadiusMeters,
        openingHours: current.openingHours
          .filter((day) => day.isOpen)
          .map((day) => ({ dayOfWeek: day.day, opensAt: day.opensAt, closesAt: day.closesAt })),
      }),
    });

    if (!response.ok) {
      const problem = await response.json().catch(() => null);
      setLocationError(problem?.detail ?? "We couldn't save your location. Please try again.");
      return false;
    }
    return true;
  }

  async function retryLocation() {
    setIsRetryingLocation(true);
    setLocationError(null);
    try {
      const succeeded = await submitLocation(getValues());
      if (succeeded) {
        router.push(DEFAULT_AUTHENTICATED_PATH);
        router.refresh();
      }
    } finally {
      setIsRetryingLocation(false);
    }
  }

  async function onSubmit(current: RegistrationFormValues) {
    setFormError(null);
    setLocationError(null);
    try {
      const formData = new FormData();
      formData.set("password", current.password);
      formData.set("legalName", current.legalName);
      formData.set("displayName", current.displayName);
      formData.set("businessPhoneNumber", current.businessPhoneNumber);
      formData.set("businessEmail", current.businessEmail);
      formData.set("businessType", current.businessType);
      formData.set("primaryCategoryId", current.primaryCategoryId);
      current.categoryIds.forEach((id) => formData.append("categoryIds", id));
      current.suggestedCategories.forEach((name) => formData.append("suggestedCategories", name));
      formData.set("certificate", current.certificate);
      if (current.logo) formData.set("logo", current.logo);
      formData.set("ownerFullName", current.ownerFullName);
      formData.set("ownerIdDocumentType", current.ownerIdDocumentType);
      formData.set("ownerIdFront", current.ownerIdFront);
      formData.set("ownerIdBack", current.ownerIdBack);

      const response = await fetch("/api/registration", { method: "POST", body: formData });
      if (!response.ok) {
        const problem = await response.json().catch(() => null);
        throw new ApiError({ status: response.status, detail: problem?.detail ?? "Registration failed" });
      }

      const locationSucceeded = await submitLocation(current);
      if (!locationSucceeded) return;

      router.push(DEFAULT_AUTHENTICATED_PATH);
      router.refresh();
    } catch (error) {
      setFormError(error instanceof ApiError ? error.message : "Something went wrong. Please try again.");
    }
  }

  if (locationError) {
    return (
      <div className="flex flex-col gap-5">
        <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
          Your business was registered successfully, but we couldn&apos;t save your location: {locationError}
        </div>
        <Button onClick={retryLocation} disabled={isRetryingLocation} className="h-11 w-full gap-2 text-base sm:w-auto sm:self-end sm:px-8">
          {isRetryingLocation ? <Loader2 className="animate-spin" /> : null}
          {isRetryingLocation ? "Retrying…" : "Retry saving location"}
        </Button>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="flex flex-col gap-8" noValidate>
      <div className="overflow-x-auto pb-1">
        <StepIndicator currentIndex={stepIndex} />
      </div>

      {currentStep === "account" ? (
        <section className="flex flex-col gap-5">
          <p className="text-sm text-muted-foreground">
            Create a password so you can sign in to your vendor dashboard with your phone number at any time.
          </p>
          <div className="grid gap-5 sm:grid-cols-2">
            <div className="flex flex-col gap-2">
              <Label htmlFor="password">Password</Label>
              <Input
                id="password"
                type="password"
                autoComplete="new-password"
                className="h-11"
                {...register("password")}
                aria-invalid={Boolean(errors.password)}
              />
              {errors.password ? <p className="text-sm text-destructive">{errors.password.message}</p> : null}
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="confirmPassword">Confirm password</Label>
              <Input
                id="confirmPassword"
                type="password"
                autoComplete="new-password"
                className="h-11"
                {...register("confirmPassword")}
                aria-invalid={Boolean(errors.confirmPassword)}
              />
              {errors.confirmPassword ? (
                <p className="text-sm text-destructive">{errors.confirmPassword.message}</p>
              ) : null}
            </div>
          </div>
        </section>
      ) : null}

      {currentStep === "business" ? (
        <section className="flex flex-col gap-5">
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
              {errors.businessPhoneNumber ? (
                <p className="text-sm text-destructive">{errors.businessPhoneNumber.message}</p>
              ) : null}
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="businessEmail">Business email</Label>
              <Input
                id="businessEmail"
                type="email"
                className="h-11"
                {...register("businessEmail")}
                aria-invalid={Boolean(errors.businessEmail)}
              />
              {errors.businessEmail ? <p className="text-sm text-destructive">{errors.businessEmail.message}</p> : null}
            </div>
          </div>

          <div className="flex flex-col gap-2">
            <Label htmlFor="businessType">Business type</Label>
            <Controller
              control={control}
              name="businessType"
              render={({ field }) => (
                <Select
                  value={field.value ?? ""}
                  onValueChange={field.onChange}
                >
                  <SelectTrigger id="businessType" className="w-full data-[size=default]:h-11">
                    <SelectValue placeholder="Select your business type" />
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
            {errors.businessType ? <p className="text-sm text-destructive">Select your business type.</p> : null}
          </div>

          <div className="flex flex-col gap-2">
            <BusinessCategoryPicker
              businessType={values.businessType}
              businessTypeLabel={values.businessType ? BUSINESS_TYPE_LABELS[values.businessType] : undefined}
              primaryCategoryId={values.primaryCategoryId}
              onPrimaryCategoryChange={(id) => setValue("primaryCategoryId", id, { shouldValidate: true })}
              primaryError={errors.primaryCategoryId?.message}
              additionalIds={values.categoryIds ?? []}
              onAdditionalIdsChange={(ids) => setValue("categoryIds", ids)}
              suggestions={values.suggestedCategories ?? []}
              onSuggestionsChange={(names) => setValue("suggestedCategories", names)}
            />
          </div>
        </section>
      ) : null}

      {currentStep === "location" ? (
        <section className="flex flex-col gap-5">
          <div className="grid gap-5 sm:grid-cols-2">
            <div className="flex flex-col gap-2">
              <Label htmlFor="locationName">Location name</Label>
              <Input
                id="locationName"
                placeholder="Main Branch"
                className="h-11"
                {...register("locationName")}
                aria-invalid={Boolean(errors.locationName)}
              />
              {errors.locationName ? <p className="text-sm text-destructive">{errors.locationName.message}</p> : null}
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="deliveryRadiusMeters">Delivery radius (meters)</Label>
              <Input
                id="deliveryRadiusMeters"
                type="number"
                min={1}
                className="h-11"
                {...register("deliveryRadiusMeters", { valueAsNumber: true })}
                aria-invalid={Boolean(errors.deliveryRadiusMeters)}
              />
              {errors.deliveryRadiusMeters ? (
                <p className="text-sm text-destructive">{errors.deliveryRadiusMeters.message}</p>
              ) : null}
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="city">City</Label>
              <Input id="city" className="h-11" {...register("city")} aria-invalid={Boolean(errors.city)} />
              {errors.city ? <p className="text-sm text-destructive">{errors.city.message}</p> : null}
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="province">Province</Label>
              <Input id="province" className="h-11" {...register("province")} aria-invalid={Boolean(errors.province)} />
              {errors.province ? <p className="text-sm text-destructive">{errors.province.message}</p> : null}
            </div>
          </div>

          <LocationMapPicker
            latitude={values.latitude ?? null}
            longitude={values.longitude ?? null}
            deliveryRadiusMeters={values.deliveryRadiusMeters || 3000}
            onPositionChange={(latitude, longitude) => {
              setValue("latitude", latitude, { shouldValidate: true });
              setValue("longitude", longitude, { shouldValidate: true });
            }}
            onAddressResolved={(address) => {
              if (!addressChosenManually) setValue("address", address, { shouldValidate: false });
            }}
            onLocationResolved={(result) => {
              if (result.address) {
                setValue("address", result.address, { shouldValidate: true });
                setAddressChosenManually(true);
              }
              if (result.city) setValue("city", result.city, { shouldValidate: true });
              if (result.province) setValue("province", result.province, { shouldValidate: true });
            }}
          />
          {errors.latitude || errors.longitude ? (
            <p className="text-sm text-destructive">Search your address or click the map to set your business location.</p>
          ) : null}

          <div className="flex flex-col gap-2">
            <Label htmlFor="address">Address</Label>
            <Input
              id="address"
              className="h-11"
              placeholder="Street, neighbourhood"
              {...register("address", {
                onChange: () => {
                  setAddressChosenManually(true);
                },
              })}
              aria-invalid={Boolean(errors.address)}
            />
            {errors.address ? <p className="text-sm text-destructive">{errors.address.message}</p> : null}
          </div>

          <Controller
            control={control}
            name="openingHours"
            render={({ field }) => (
              <OpeningHoursEditor
                value={field.value}
                onChange={field.onChange}
                errors={
                  Array.isArray(errors.openingHours)
                    ? errors.openingHours.map((day) => day?.closesAt?.message)
                    : undefined
                }
              />
            )}
          />
          {errors.openingHours && !Array.isArray(errors.openingHours) ? (
            <p className="text-sm text-destructive">{errors.openingHours.message}</p>
          ) : null}
        </section>
      ) : null}

      {currentStep === "owner" ? (
        <section className="flex flex-col gap-5">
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
                      <SelectValue placeholder="Select document type" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="NATIONAL_ID">National ID</SelectItem>
                      <SelectItem value="PASSPORT">Passport</SelectItem>
                    </SelectContent>
                  </Select>
                )}
              />
              {errors.ownerIdDocumentType ? (
                <p className="text-sm text-destructive">{errors.ownerIdDocumentType.message}</p>
              ) : null}
            </div>
          </div>
        </section>
      ) : null}

      {currentStep === "documents" ? (
        <section className="flex flex-col gap-5">
          <DocumentUploadCard
            id="certificate"
            label="Business registration certificate"
            file={values.certificate}
            onChange={(file) => setValue("certificate", file as File, { shouldValidate: true })}
            error={errors.certificate?.message}
          />
          <DocumentUploadCard
            id="logo"
            label="Business logo (optional)"
            file={values.logo}
            accept="image/jpeg,image/png,image/webp"
            hint="JPG, PNG or WebP · shown in your dashboard"
            onChange={(file) => setValue("logo", file, { shouldValidate: true })}
            error={errors.logo?.message}
          />
          <div className="grid gap-5 sm:grid-cols-2">
            <DocumentUploadCard
              id="ownerIdFront"
              label="ID document (front)"
              file={values.ownerIdFront}
              onChange={(file) => setValue("ownerIdFront", file as File, { shouldValidate: true })}
              error={errors.ownerIdFront?.message}
            />
            <DocumentUploadCard
              id="ownerIdBack"
              label="ID document (back)"
              file={values.ownerIdBack}
              onChange={(file) => setValue("ownerIdBack", file as File, { shouldValidate: true })}
              error={errors.ownerIdBack?.message}
            />
          </div>
        </section>
      ) : null}

      {currentStep === "review" ? (
        <section className="flex flex-col gap-6">
          <div className="rounded-lg border p-4">
            <h3 className="mb-2 text-sm font-semibold text-muted-foreground uppercase">Business</h3>
            <ReviewRow label="Legal name" value={values.legalName} />
            <ReviewRow label="Display name" value={values.displayName} />
            <ReviewRow label="Phone" value={values.businessPhoneNumber} />
            <ReviewRow label="Email" value={values.businessEmail} />
            <ReviewRow label="Business type" value={values.businessType ? BUSINESS_TYPE_LABELS[values.businessType] : "—"} />
            <ReviewRow label="Additional categories" value={String(values.categoryIds?.length ?? 0)} />
            <ReviewRow label="Suggested categories" value={values.suggestedCategories?.join(", ") || "—"} />
          </div>
          <div className="rounded-lg border p-4">
            <h3 className="mb-2 text-sm font-semibold text-muted-foreground uppercase">Location</h3>
            <ReviewRow label="Name" value={values.locationName} />
            <ReviewRow label="Address" value={values.address} />
            <ReviewRow label="City" value={values.city} />
            <ReviewRow label="Province" value={values.province} />
            <ReviewRow
              label="Coordinates"
              value={values.latitude && values.longitude ? `${values.latitude.toFixed(5)}, ${values.longitude.toFixed(5)}` : "—"}
            />
            <ReviewRow label="Delivery radius" value={`${values.deliveryRadiusMeters} m`} />
            <ReviewRow
              label="Opening hours"
              value={
                values.openingHours
                  .filter((day) => day.isOpen)
                  .map((day) => `${DAY_LABELS[day.day].slice(0, 3)} ${day.opensAt}–${day.closesAt}${closesNextDay(day.opensAt, day.closesAt) ? " (+1)" : ""}`)
                  .join(" · ") || "—"
              }
            />
          </div>
          <div className="rounded-lg border p-4">
            <h3 className="mb-2 text-sm font-semibold text-muted-foreground uppercase">Owner &amp; documents</h3>
            <ReviewRow label="Owner name" value={values.ownerFullName} />
            <ReviewRow label="ID type" value={ID_DOCUMENT_LABELS[values.ownerIdDocumentType] ?? "—"} />
            <ReviewRow label="Logo" value={values.logo?.name ?? "—"} />
            <ReviewRow label="Certificate" value={values.certificate?.name ?? "—"} />
            <ReviewRow label="ID front" value={values.ownerIdFront?.name ?? "—"} />
            <ReviewRow label="ID back" value={values.ownerIdBack?.name ?? "—"} />
          </div>
          <p className="text-sm text-muted-foreground">
            By submitting, you confirm the information above is accurate to the best of your knowledge.
          </p>
        </section>
      ) : null}

      {formError ? (
        <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
          {formError}
        </div>
      ) : null}

      <div className="flex items-center justify-between gap-3">
        <Button type="button" variant="outline" onClick={goBack} disabled={stepIndex === 0} className="h-11 gap-2">
          <ChevronLeft className="size-4" />
          Back
        </Button>

        {currentStep === "review" ? (
          <Button type="button" onClick={handleSubmit(onSubmit)} disabled={isSubmitting} className="h-11 gap-2 text-base px-8">
            {isSubmitting ? <Loader2 className="animate-spin" /> : null}
            {isSubmitting ? "Submitting…" : "Submit application"}
          </Button>
        ) : (
          <Button type="button" onClick={goNext} className="h-11 gap-2 text-base px-8">
            Next
            <ChevronRight className="size-4" />
          </Button>
        )}
      </div>
    </form>
  );
}
