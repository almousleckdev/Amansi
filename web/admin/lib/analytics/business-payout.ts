import type { Balance } from "./balance";
import type { LocationBalance } from "./location-balance";

export type BusinessPayout = {
  currency: string;
  balance: Balance;
  locations: LocationBalance[];
};
