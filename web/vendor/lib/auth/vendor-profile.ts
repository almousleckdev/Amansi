import type { VendorStaffRole } from "./vendor-staff-role";
import type { VendorPermission } from "./vendor-permission";
import type { BusinessStatus } from "./business-status";

export type VendorProfile = {
  staffAccountId: string;
  phoneNumber: string;
  role: VendorStaffRole;
  businessId: string;
  businessDisplayName: string;
  businessStatus: BusinessStatus;
  businessLogoUrl: string | null;
  businessRejectionReason: string | null;
  businessCanResubmit: boolean;
  businessStatusReason: string | null;
  permissions: VendorPermission[];
  mustChangePassword: boolean;
};
