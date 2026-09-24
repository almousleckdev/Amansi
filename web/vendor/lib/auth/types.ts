export type VendorStaffRole = "OWNER" | "MANAGER" | "STAFF";

export type BusinessStatus = "PENDING_REVIEW" | "ACTIVE" | "SUSPENDED" | "DEACTIVATED";

export type VendorProfile = {
  staffAccountId: string;
  phoneNumber: string;
  role: VendorStaffRole;
  businessId: string;
  businessDisplayName: string;
  businessStatus: BusinessStatus;
  businessLogoUrl: string | null;
};

export type TokenPair = {
  accessToken: string;
  refreshToken: string;
};

export type VendorAuthenticationResult =
  | { linkedToBusiness: true; accessToken: string; refreshToken: string }
  | { linkedToBusiness: false; onboardingToken: string; staffAccountId: string };
