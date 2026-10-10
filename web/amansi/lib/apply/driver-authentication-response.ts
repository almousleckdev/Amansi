export type DriverAuthenticationResponse = {
  approved: boolean;
  accessToken: string | null;
  refreshToken: string | null;
  statusToken: string | null;
  status: string | null;
  onboardingCompleted: boolean | null;
  statusReason: string | null;
  canResubmit: boolean;
};
