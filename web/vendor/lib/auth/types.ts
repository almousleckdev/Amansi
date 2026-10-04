export type VendorStaffRole = "OWNER" | "MANAGER" | "STAFF";

export type VendorPermission =
  | "PROFILE_UPDATE"
  | "LOCATION_READ"
  | "LOCATION_MANAGE"
  | "STAFF_READ"
  | "STAFF_MANAGE"
  | "STAFF_ROLE_ASSIGN"
  | "MENU_READ"
  | "MENU_UPDATE"
  | "ORDER_READ"
  | "ORDER_UPDATE"
  | "BOOKING_READ"
  | "BOOKING_UPDATE"
  | "FINANCE_READ";

export type BusinessStatus = "PENDING_REVIEW" | "REJECTED" | "ACTIVE" | "SUSPENDED" | "DEACTIVATED" | "DELETED";

export type VendorProfile = {
  staffAccountId: string;
  phoneNumber: string;
  role: VendorStaffRole;
  businessId: string;
  businessDisplayName: string;
  businessStatus: BusinessStatus;
  businessLogoUrl: string | null;
  businessRejectionReason: string | null;
  businessStatusReason: string | null;
  permissions: VendorPermission[];
  mustChangePassword: boolean;
};

export type TokenPair = {
  accessToken: string;
  refreshToken: string;
};

export type VendorAuthenticationResult =
  | { linkedToBusiness: true; accessToken: string; refreshToken: string }
  | { linkedToBusiness: false; onboardingToken: string; staffAccountId: string };
