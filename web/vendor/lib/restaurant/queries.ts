import { clientFetch } from "@/lib/api/client";
import type { BusinessProfile, RestaurantLocation, StaffMember } from "./types";

export const BUSINESS_PROFILE_KEY = ["restaurant", "profile"] as const;
export const LOCATIONS_KEY = ["restaurant", "locations"] as const;
export const STAFF_KEY = ["restaurant", "staff"] as const;

export const fetchBusinessProfile = () => clientFetch<BusinessProfile>("/api/restaurant/business");
export const fetchLocations = () => clientFetch<RestaurantLocation[]>("/api/restaurant/locations");
export const fetchStaff = () => clientFetch<StaffMember[]>("/api/restaurant/staff");
