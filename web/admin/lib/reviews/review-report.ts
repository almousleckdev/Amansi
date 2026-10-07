import type { ReportReason } from "./report-reason";
import type { ReportStatus } from "./report-status";

export type ReviewReport = {
  id: string;
  reviewId: string;
  businessName: string;
  reporterType: "VENDOR" | "CUSTOMER";
  reason: ReportReason;
  details: string | null;
  status: ReportStatus;
  createdAt: string;
  resolvedAt: string | null;
  resolutionNote: string | null;
  reviewerName: string;
  rating: number;
  comment: string | null;
  reviewHidden: boolean;
};
