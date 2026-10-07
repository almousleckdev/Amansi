"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { LocationMapPicker } from "@/components/forms/location-map-picker";
import { clientFetch } from "@/lib/api/client";
import { toApiHours } from "@/lib/restaurant/hours";
import { LOCATIONS_KEY } from "@/lib/restaurant/queries";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { DEFAULT_OPENING_HOURS } from "@/lib/validation/registration-schema";
import { locationFormSchema } from "@/lib/validation/restaurant-schemas";
import { type LocationFormValues } from "@/lib/validation/location-form-values";
import { ApiError } from "@/types/api-error";

const DEFAULT_RADIUS_METERS = "3000";

function LocationForm({ location, onSaved }: { location: RestaurantLocation | null; onSaved: () => void }) {
  const queryClient = useQueryClient();
  const [addressChosenManually, setAddressChosenManually] = useState(false);

  const {
    register,
    control,
    handleSubmit,
    setValue,
    formState: { errors },
  } = useForm<LocationFormValues>({
    resolver: zodResolver(locationFormSchema),
    defaultValues: {
      name: location?.name ?? "",
      address: location?.address ?? "",
      city: location?.city ?? "",
      province: location?.province ?? "",
      latitude: location?.latitude,
      longitude: location?.longitude,
      deliveryRadiusMeters: String(location?.deliveryRadiusMeters ?? DEFAULT_RADIUS_METERS),
    },
  });

  const values = useWatch({ control });

  const mutation = useMutation({
    mutationFn: (form: LocationFormValues) => {
      const details = {
        name: form.name,
        address: form.address,
        city: form.city,
        province: form.province,
        latitude: form.latitude,
        longitude: form.longitude,
        deliveryRadiusMeters: Number(form.deliveryRadiusMeters),
      };
      if (location) {
        return clientFetch(`/api/restaurant/locations/${location.id}`, { method: "PUT", body: details });
      }
      return clientFetch("/api/restaurant/locations", {
        method: "POST",
        body: { ...details, openingHours: toApiHours(DEFAULT_OPENING_HOURS) },
      });
    },
    onSuccess: async () => {
      toast.success(location ? "Location updated." : "Location created. Set its opening hours next.");
      await queryClient.invalidateQueries({ queryKey: LOCATIONS_KEY });
      onSaved();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the location."),
  });

  return (
    <form onSubmit={handleSubmit((form) => mutation.mutate(form))} className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="location-name">Location name</Label>
        <Input id="location-name" className="h-11" placeholder="e.g. Hamdallaye branch" {...register("name")} />
        {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
      </div>

      <div className="flex flex-col gap-2">
        <Label>Position on the map</Label>
        <LocationMapPicker
          latitude={values.latitude ?? null}
          longitude={values.longitude ?? null}
          deliveryRadiusMeters={Number(values.deliveryRadiusMeters) || Number(DEFAULT_RADIUS_METERS)}
          onPositionChange={(latitude, longitude) => {
            setValue("latitude", latitude, { shouldValidate: true });
            setValue("longitude", longitude, { shouldValidate: true });
          }}
          onLocationResolved={(result) => {
            if (result.city) setValue("city", result.city, { shouldValidate: true });
            if (result.province) setValue("province", result.province, { shouldValidate: true });
            if (result.address) {
              setValue("address", result.address, { shouldValidate: true });
              setAddressChosenManually(false);
            }
          }}
          onAddressResolved={(address) => {
            if (!addressChosenManually) setValue("address", address, { shouldValidate: false });
          }}
        />
        {errors.latitude ? <p className="text-sm text-destructive">{errors.latitude.message}</p> : null}
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="location-address">Address</Label>
        <Input
          id="location-address"
          className="h-11"
          placeholder="Street, neighbourhood"
          {...register("address", { onChange: () => setAddressChosenManually(true) })}
        />
        {errors.address ? <p className="text-sm text-destructive">{errors.address.message}</p> : null}
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="location-city">City</Label>
          <Input id="location-city" className="h-11" {...register("city")} />
          {errors.city ? <p className="text-sm text-destructive">{errors.city.message}</p> : null}
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="location-province">Province</Label>
          <Input id="location-province" className="h-11" {...register("province")} />
          {errors.province ? <p className="text-sm text-destructive">{errors.province.message}</p> : null}
        </div>
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="location-radius">Delivery radius (metres)</Label>
        <Input id="location-radius" className="h-11" inputMode="numeric" {...register("deliveryRadiusMeters")} />
        {errors.deliveryRadiusMeters ? <p className="text-sm text-destructive">{errors.deliveryRadiusMeters.message}</p> : null}
      </div>

      <Button type="submit" className="h-11" disabled={mutation.isPending}>
        {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
        {location ? "Save changes" : "Create location"}
      </Button>
    </form>
  );
}

export function LocationFormSheet({
  open,
  location,
  onClose,
}: {
  open: boolean;
  location: RestaurantLocation | null;
  onClose: () => void;
}) {
  return (
    <Sheet open={open} onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{location ? location.name : "New location"}</SheetTitle>
          <SheetDescription>
            {location ? "Update this location's details and delivery area." : "Add another location where you serve customers."}
          </SheetDescription>
        </SheetHeader>
        {open ? (
          <div className="px-4 pb-6">
            <LocationForm key={location?.id ?? "new"} location={location} onSaved={onClose} />
          </div>
        ) : null}
      </SheetContent>
    </Sheet>
  );
}
