"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMemo, useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { clientFetch } from "@/lib/api/client-fetch";
import { createRiderVehicleSchema } from "@/lib/apply/rider/rider-vehicle-schema";
import type { RiderVehicleValues } from "@/lib/apply/rider/rider-vehicle-values";
import { VEHICLE_TYPES } from "@/lib/apply/rider/vehicle-types";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { AlertMessage } from "../shared/alert-message";
import { errorText } from "../shared/error-text";
import { isSessionExpired } from "../shared/session-expired";
import { TextField } from "../shared/text-field";
import { WizardNavigation } from "../shared/wizard-navigation";

type RiderVehicleStepProps = {
  copy: ApplicationCopy;
  defaultValues?: RiderVehicleValues;
  onBack: () => void;
  onDone: (values: RiderVehicleValues) => void;
  onSessionExpired: () => void;
};

export function RiderVehicleStep({ copy, defaultValues, onBack, onDone, onSessionExpired }: RiderVehicleStepProps) {
  const schema = useMemo(() => createRiderVehicleSchema(copy.validation), [copy.validation]);
  const { register, control, handleSubmit, formState } = useForm<RiderVehicleValues>({ resolver: zodResolver(schema), defaultValues });
  const [formError, setFormError] = useState<string>();
  const vehicleType = useWatch({ control, name: "vehicleType" });
  const { vehicle } = copy.rider;
  const { errors, isSubmitting } = formState;
  const needsPlateAndColor = Boolean(vehicleType) && vehicleType !== "BICYCLE";

  async function submit(values: RiderVehicleValues) {
    setFormError(undefined);
    try {
      await clientFetch("/api/apply/rider/details", { method: "PUT", body: values });
      onDone(values);
    } catch (error) {
      if (isSessionExpired(error)) onSessionExpired();
      else setFormError(errorText(error, copy.common.genericError));
    }
  }

  return (
    <form onSubmit={handleSubmit(submit)} noValidate className="space-y-8">
      <h2 className="text-2xl font-extrabold text-forest-950">{vehicle.title}</h2>
      <TextField id="nationalIdNumber" label={vehicle.nationalId} error={errors.nationalIdNumber?.message} {...register("nationalIdNumber")} />
      <fieldset>
        <legend className="mb-3 text-sm font-semibold text-forest-950">{vehicle.vehicleType}</legend>
        <div className="grid gap-3 sm:grid-cols-3">
          {VEHICLE_TYPES.map((type) => (
            <label
              key={type}
              className={`flex cursor-pointer items-center gap-3 rounded-2xl border bg-white p-4 text-[15px] font-semibold text-forest-950 transition hover:border-forest-700 has-[:checked]:border-forest-900 has-[:checked]:bg-forest-100 ${errors.vehicleType ? "border-clay-500" : "border-line"}`}
            >
              <input type="radio" value={type} className="size-4 accent-forest-900" {...register("vehicleType")} />
              {vehicle.types[type]}
            </label>
          ))}
        </div>
        {errors.vehicleType ? (
          <p role="alert" className="mt-2 text-sm font-medium text-clay-500">
            {errors.vehicleType.message}
          </p>
        ) : null}
      </fieldset>
      {needsPlateAndColor ? (
        <div className="grid gap-5 sm:grid-cols-2">
          <TextField id="vehiclePlateNumber" label={vehicle.plate} error={errors.vehiclePlateNumber?.message} {...register("vehiclePlateNumber")} />
          <TextField id="vehicleColor" label={vehicle.color} error={errors.vehicleColor?.message} {...register("vehicleColor")} />
        </div>
      ) : null}
      {formError ? <AlertMessage>{formError}</AlertMessage> : null}
      <WizardNavigation backLabel={copy.common.back} nextLabel={copy.common.continue} canGoBack loading={isSubmitting} onBack={onBack} onNext={handleSubmit(submit)} />
    </form>
  );
}
