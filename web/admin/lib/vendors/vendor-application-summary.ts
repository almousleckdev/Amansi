import type { BusinessStatus } from "./business-status";

export type VendorApplicationSummary = {
  id: string;
  legalName: string;
  displayName: string;
  businessType: string;
  status: BusinessStatus;
  rejectionReason: string | null;
  statusReason: string | null;
  resubmissionCount: number;
  resubmissionAllowed: boolean;
  submittedAt: string;
};
