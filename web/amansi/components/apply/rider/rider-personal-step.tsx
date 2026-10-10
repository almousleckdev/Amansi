"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMemo, useState } from "react";
import { useForm } from "react-hook-form";
import { clientFetch } from "@/lib/api/client-fetch";
import { createRiderPersonalSchema } from "@/lib/apply/rider/rider-personal-schema";
import type { RiderPersonalValues } from "@/lib/apply/rider/rider-personal-values";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { AlertMessage } from "../shared/alert-message";
import { errorText } from "../shared/error-text";
import { isSessionExpired } from "../shared/session-expired";
import { TextField } from "../shared/text-field";
import { WizardNavigation } from "../shared/wizard-navigation";

type RiderPersonalStepProps = {
  copy: ApplicationCopy;
  defaultValues?: RiderPersonalValues;
  onDone: (values: RiderPersonalValues) => void;
  onSessionExpired: () => void;
};

export function RiderPersonalStep({ copy, defaultValues, onDone, onSessionExpired }: RiderPersonalStepProps) {
  const schema = useMemo(() => createRiderPersonalSchema(copy.validation), [copy.validation]);
  const { register, handleSubmit, formState } = useForm<RiderPersonalValues>({ resolver: zodResolver(schema), defaultValues });
  const [formError, setFormError] = useState<string>();
  const { personal } = copy.rider;
  const { errors, isSubmitting } = formState;

  async function submit(values: RiderPersonalValues) {
    setFormError(undefined);
    try {
      await clientFetch("/api/apply/rider/personal-info", { method: "PUT", body: values });
      onDone(values);
    } catch (error) {
      if (isSessionExpired(error)) onSessionExpired();
      else setFormError(errorText(error, copy.common.genericError));
    }
  }

  return (
    <form onSubmit={handleSubmit(submit)} noValidate className="space-y-8">
      <div>
        <h2 className="text-2xl font-extrabold text-forest-950">{personal.title}</h2>
        <p className="mt-2 text-muted">{personal.intro}</p>
      </div>
      <div className="grid gap-5 sm:grid-cols-2">
        <TextField id="firstName" autoComplete="given-name" label={personal.firstName} error={errors.firstName?.message} {...register("firstName")} />
        <TextField id="lastName" autoComplete="family-name" label={personal.lastName} error={errors.lastName?.message} {...register("lastName")} />
        <TextField id="province" label={personal.province} error={errors.province?.message} {...register("province")} />
        <TextField id="city" label={personal.city} error={errors.city?.message} {...register("city")} />
      </div>
      <div className="space-y-5">
        <h3 className="text-lg font-extrabold text-forest-950">{personal.emergencyTitle}</h3>
        <div className="grid gap-5 sm:grid-cols-2">
          <TextField id="emergencyName" label={personal.contactName} error={errors.emergencyName?.message} {...register("emergencyName")} />
          <TextField id="emergencyRelationship" label={personal.relationship} error={errors.emergencyRelationship?.message} {...register("emergencyRelationship")} />
          <TextField id="emergencyPhone" type="tel" inputMode="tel" label={personal.contactPhone} error={errors.emergencyPhone?.message} shellClassName="sm:col-span-2" {...register("emergencyPhone")} />
        </div>
      </div>
      {formError ? <AlertMessage>{formError}</AlertMessage> : null}
      <WizardNavigation backLabel={copy.common.back} nextLabel={copy.common.continue} canGoBack={false} loading={isSubmitting} onBack={() => undefined} onNext={handleSubmit(submit)} />
    </form>
  );
}
