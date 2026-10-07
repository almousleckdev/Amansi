import type { VendorApplicationSummary } from "./vendor-application-summary";
import type { VendorApplicationOwner } from "./vendor-application-owner";
import type { VendorApplicationLocation } from "./vendor-application-location";

export type VendorApplicationDetail = {
  summary: VendorApplicationSummary;
  businessPhoneNumber: string;
  businessEmail: string;
  certificateDocumentUrl: string | null;
  logoUrl: string | null;
  owner: VendorApplicationOwner | null;
  categories: string[];
  locations: VendorApplicationLocation[];
};
