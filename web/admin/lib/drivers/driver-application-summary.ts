import type { DriverAccountStatus } from "./driver-account-status";

export type DriverApplicationSummary = {
  id: string;
  phoneNumber: string;
  fullName: string | null;
  city: string | null;
  province: string | null;
  status: DriverAccountStatus;
  statusReason: string | null;
  submitted: boolean;
  submittedAt: string | null;
  resubmissionCount: number;
  resubmissionAllowed: boolean;
  createdAt: string;
};
