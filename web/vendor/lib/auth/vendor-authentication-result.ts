export type VendorAuthenticationResult =
  | { linkedToBusiness: true; accessToken: string; refreshToken: string }
  | { linkedToBusiness: false; onboardingToken: string; staffAccountId: string };
