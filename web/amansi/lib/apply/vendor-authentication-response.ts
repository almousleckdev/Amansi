export type VendorAuthenticationResponse = {
  linkedToBusiness: boolean;
  accessToken: string | null;
  refreshToken: string | null;
  onboardingToken: string | null;
  staffAccountId: string | null;
};
