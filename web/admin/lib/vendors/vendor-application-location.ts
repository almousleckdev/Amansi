import type { VendorApplicationDayHours } from "./vendor-application-day-hours";

export type VendorApplicationLocation = {
  name: string;
  address: string;
  city: string;
  province: string;
  latitude: number;
  longitude: number;
  deliveryRadiusMeters: number;
  openingHours: VendorApplicationDayHours[];
};
