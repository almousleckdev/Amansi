import type { LocationStatus } from "./location-status";

export type ServiceArea = {
  locationId: string;
  businessId: string;
  businessName: string;
  locationName: string;
  city: string;
  province: string;
  address: string;
  status: LocationStatus;
  deliveryRadiusMeters: number;
};
