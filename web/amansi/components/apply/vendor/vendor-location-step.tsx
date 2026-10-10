"use client";

import { useState } from "react";
import { Controller, useWatch } from "react-hook-form";
import { FieldShell } from "../shared/field-shell";
import { TextField } from "../shared/text-field";
import { LocationMapPicker } from "./location-map-picker";
import { OpeningHoursEditor } from "./opening-hours-editor";
import type { VendorStepProps } from "./vendor-step-props";

const DEFAULT_RADIUS_METERS = 3000;

export function VendorLocationStep({ copy, form }: VendorStepProps) {
  const { register, control, setValue, formState } = form;
  const { errors } = formState;
  const { location } = copy.vendor;
  const [addressChosenManually, setAddressChosenManually] = useState(false);
  const latitude = useWatch({ control, name: "latitude" });
  const longitude = useWatch({ control, name: "longitude" });
  const radius = useWatch({ control, name: "deliveryRadiusMeters" });
  const address = register("address");

  return (
    <section className="space-y-6">
      <div className="grid gap-5 sm:grid-cols-2">
        <TextField id="locationName" label={location.name} placeholder={location.namePlaceholder} error={errors.locationName?.message} {...register("locationName")} />
        <TextField
          id="deliveryRadiusMeters"
          type="number"
          min={1}
          label={location.radius}
          error={errors.deliveryRadiusMeters?.message}
          {...register("deliveryRadiusMeters", { valueAsNumber: true })}
        />
        <TextField id="city" label={location.city} error={errors.city?.message} {...register("city")} />
        <TextField id="province" label={location.province} error={errors.province?.message} {...register("province")} />
      </div>

      <LocationMapPicker
        copy={location}
        latitude={latitude ?? null}
        longitude={longitude ?? null}
        deliveryRadiusMeters={radius || DEFAULT_RADIUS_METERS}
        onPositionChange={(lat, lng) => {
          setValue("latitude", lat, { shouldValidate: true });
          setValue("longitude", lng, { shouldValidate: true });
        }}
        onAddressResolved={(resolved) => {
          if (!addressChosenManually) setValue("address", resolved, { shouldValidate: false });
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
        <p role="alert" className="text-sm font-medium text-clay-500">
          {errors.latitude?.message ?? errors.longitude?.message}
        </p>
      ) : null}

      <TextField
        id="address"
        label={location.address}
        placeholder={location.addressPlaceholder}
        error={errors.address?.message}
        {...address}
        onChange={(event) => {
          setAddressChosenManually(true);
          return address.onChange(event);
        }}
      />

      <Controller
        control={control}
        name="openingHours"
        render={({ field }) => (
          <FieldShell id="openingHours" label="" error={!Array.isArray(errors.openingHours) ? errors.openingHours?.message : undefined}>
            <OpeningHoursEditor
              copy={location.hours}
              days={copy.days}
              value={field.value}
              onChange={field.onChange}
              errors={Array.isArray(errors.openingHours) ? errors.openingHours.map((day) => day?.closesAt?.message) : undefined}
            />
          </FieldShell>
        )}
      />
    </section>
  );
}
