import type { LocationStatus } from "./location-status";
import type { ApiDayHours } from "./api-day-hours";

export type RestaurantLocation = {
  id: string;
  name: string;
  address: string;
  city: string;
  province: string;
  latitude: number;
  longitude: number;
  status: LocationStatus;
  deliveryRadiusMeters: number;
  bookingCapacityPerSlot: number;
  openingHours: ApiDayHours[];
};
