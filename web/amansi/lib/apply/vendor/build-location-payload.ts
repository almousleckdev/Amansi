import type { VendorFormValues } from "./vendor-form-values";

export function buildLocationPayload(values: VendorFormValues) {
  return {
    name: values.locationName,
    address: values.address,
    city: values.city,
    province: values.province,
    latitude: values.latitude,
    longitude: values.longitude,
    deliveryRadiusMeters: values.deliveryRadiusMeters,
    openingHours: values.openingHours
      .filter((day) => day.isOpen)
      .map((day) => ({ dayOfWeek: day.day, opensAt: day.opensAt, closesAt: day.closesAt })),
  };
}
