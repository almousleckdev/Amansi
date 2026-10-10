"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useEffect, useMemo, useRef, useState, type ComponentType } from "react";
import { useForm } from "react-hook-form";
import { clientFetch } from "@/lib/api/client-fetch";
import { buildLocationPayload } from "@/lib/apply/vendor/build-location-payload";
import { buildRegistrationFormData } from "@/lib/apply/vendor/build-registration-form-data";
import { DEFAULT_OPENING_HOURS } from "@/lib/apply/vendor/default-opening-hours";
import { createVendorRegistrationSchema } from "@/lib/apply/vendor/vendor-registration-schema";
import type { VendorFormValues } from "@/lib/apply/vendor/vendor-form-values";
import type { VendorStepKey } from "@/lib/apply/vendor/vendor-step-key";
import { VENDOR_STEP_FIELDS } from "@/lib/apply/vendor/vendor-step-fields";
import { VENDOR_STEPS } from "@/lib/apply/vendor/vendor-steps";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { ActionButton } from "../shared/action-button";
import { AlertMessage } from "../shared/alert-message";
import { errorText } from "../shared/error-text";
import { isSessionExpired } from "../shared/session-expired";
import { StepIndicator } from "../shared/step-indicator";
import { WizardNavigation } from "../shared/wizard-navigation";
import { applyCrossFieldChecks } from "./apply-cross-field-checks";
import { LocationRetryPanel } from "./location-retry-panel";
import { VendorAccountStep } from "./vendor-account-step";
import { VendorBusinessStep } from "./vendor-business-step";
import { VendorDocumentsStep } from "./vendor-documents-step";
import { VendorLocationStep } from "./vendor-location-step";
import { VendorOwnerStep } from "./vendor-owner-step";
import { VendorReviewStep } from "./vendor-review-step";
import type { VendorStepProps } from "./vendor-step-props";

const STEP_COMPONENTS: Record<VendorStepKey, ComponentType<VendorStepProps>> = {
  account: VendorAccountStep,
  business: VendorBusinessStep,
  location: VendorLocationStep,
  owner: VendorOwnerStep,
  documents: VendorDocumentsStep,
  review: VendorReviewStep,
};

const DEFAULT_RADIUS_METERS = 3000;

type VendorWizardProps = {
  copy: ApplicationCopy;
  onSubmitted: () => void;
  onSessionExpired: () => void;
};

export function VendorWizard({ copy, onSubmitted, onSessionExpired }: VendorWizardProps) {
  const schema = useMemo(() => createVendorRegistrationSchema(copy.validation), [copy.validation]);
  const form = useForm<VendorFormValues>({
    resolver: zodResolver(schema),
    defaultValues: {
      password: "",
      confirmPassword: "",
      address: "",
      openingHours: DEFAULT_OPENING_HOURS,
      categoryIds: [],
      suggestedCategories: [],
      deliveryRadiusMeters: DEFAULT_RADIUS_METERS,
    },
  });
  const [stepIndex, setStepIndex] = useState(0);
  const [formError, setFormError] = useState<string>();
  const [locationError, setLocationError] = useState<string>();
  const [retrying, setRetrying] = useState(false);
  const container = useRef<HTMLDivElement>(null);
  const firstRender = useRef(true);

  const step = VENDOR_STEPS[stepIndex];
  const labels = VENDOR_STEPS.map((key) => copy.vendor.steps[key]);
  const StepComponent = STEP_COMPONENTS[step];

  useEffect(() => {
    if (firstRender.current) {
      firstRender.current = false;
      return;
    }
    container.current?.scrollIntoView({ behavior: "smooth", block: "start" });
  }, [stepIndex]);

  async function goNext() {
    const valid = await form.trigger(VENDOR_STEP_FIELDS[step], { shouldFocus: true });
    if (!valid || !applyCrossFieldChecks(step, form, copy.validation)) return;
    setStepIndex((index) => Math.min(index + 1, VENDOR_STEPS.length - 1));
  }

  async function saveLocation(values: VendorFormValues): Promise<boolean> {
    try {
      await clientFetch("/api/apply/vendor/location", { method: "POST", body: buildLocationPayload(values) });
      return true;
    } catch (error) {
      setLocationError(errorText(error, copy.common.genericError));
      return false;
    }
  }

  async function submit(values: VendorFormValues) {
    setFormError(undefined);
    setLocationError(undefined);
    try {
      await clientFetch("/api/apply/vendor/registration", { method: "POST", body: buildRegistrationFormData(values) });
    } catch (error) {
      if (isSessionExpired(error)) onSessionExpired();
      else setFormError(errorText(error, copy.common.genericError));
      return;
    }
    if (await saveLocation(values)) onSubmitted();
  }

  async function retryLocation() {
    setRetrying(true);
    setLocationError(undefined);
    try {
      if (await saveLocation(form.getValues())) onSubmitted();
    } finally {
      setRetrying(false);
    }
  }

  if (locationError) {
    return <LocationRetryPanel copy={copy.vendor} reason={locationError} retrying={retrying} onRetry={retryLocation} />;
  }

  const submitting = form.formState.isSubmitting;
  return (
    <div ref={container} className="scroll-mt-28 space-y-8">
      <StepIndicator labels={labels} currentIndex={stepIndex} progress={fillTemplate(copy.common.stepOf, { current: stepIndex + 1, total: VENDOR_STEPS.length })} />
      <form onSubmit={(event) => event.preventDefault()} noValidate className="space-y-8">
        <StepComponent copy={copy} form={form} />
        {formError ? <AlertMessage>{formError}</AlertMessage> : null}
        {step === "review" ? (
          <div className="flex items-center justify-between gap-3 border-t border-line pt-6">
            <ActionButton type="button" variant="outline" onClick={() => setStepIndex(stepIndex - 1)} disabled={submitting}>
              {copy.common.back}
            </ActionButton>
            <ActionButton type="button" onClick={form.handleSubmit(submit)} loading={submitting}>
              {submitting ? copy.vendor.submitting : copy.vendor.submit}
            </ActionButton>
          </div>
        ) : (
          <WizardNavigation
            backLabel={copy.common.back}
            nextLabel={copy.common.continue}
            canGoBack={stepIndex > 0}
            onBack={() => setStepIndex(stepIndex - 1)}
            onNext={goNext}
          />
        )}
      </form>
    </div>
  );
}
