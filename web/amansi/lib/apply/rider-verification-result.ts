export type RiderVerificationResult = {
  approved: boolean;
  status: string | null;
  onboardingCompleted: boolean;
  statusReason: string | null;
  canResubmit: boolean;
};
