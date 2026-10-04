export type BusinessProfile = {
  id: string;
  legalName: string;
  displayName: string;
  description: string | null;
  businessPhoneNumber: string;
  businessEmail: string;
  businessType: string;
  status: string;
  logoUrl: string | null;
  coverImageUrl: string | null;
};

export type LocationStatus = "OPEN" | "CLOSED" | "TEMPORARILY_UNAVAILABLE";

export type ApiDayHours = { dayOfWeek: string; opensAt: string; closesAt: string };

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

export type StaffMember = {
  id: string;
  phoneNumber: string;
  role: "OWNER" | "MANAGER" | "STAFF";
  active: boolean;
  createdAt: string;
};
