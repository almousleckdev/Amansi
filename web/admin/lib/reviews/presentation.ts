import type { FeedbackAuthorType } from "./feedback-author-type";
import type { FeedbackKind } from "./feedback-kind";
import type { FeedbackStatus } from "./feedback-status";
import type { FeedbackTopic } from "./feedback-topic";
import type { ReportReason } from "./report-reason";
import type { ReportsType } from "./reports-type";
import type { ReportStatus } from "./report-status";
import type { ReviewsAbout } from "./reviews-about";
import type { ReviewKind } from "./review-kind";
import type { VisitMarks } from "./visit-marks";

export const REVIEWS_PAGE_SIZE = 20;

export const REPORT_REASON_LABELS: Record<ReportReason, string> = {
  SPAM: "Spam or advertising",
  OFFENSIVE: "Offensive or abusive",
  FAKE: "Not a real customer",
  PRIVACY: "Shares private information",
  OTHER: "Something else",
};

export const REPORT_STATUS_LABELS: Record<ReportStatus, string> = {
  OPEN: "To review",
  RESOLVED: "Review removed",
  DISMISSED: "Dismissed",
};

export const REPORT_STATUS_OPTIONS = (["OPEN", "RESOLVED", "DISMISSED"] as ReportStatus[]).map((value) => ({
  value,
  label: REPORT_STATUS_LABELS[value],
}));

export const VISIBILITY_OPTIONS = [
  { value: "VISIBLE", label: "Visible" },
  { value: "HIDDEN", label: "Hidden" },
];

export const RATING_OPTIONS = [5, 4, 3, 2, 1].map((value) => ({
  value: String(value),
  label: value === 1 ? "1 star" : `${value} stars`,
}));

export const REVIEW_KIND_LABELS: Record<ReviewKind, string> = {
  DELIVERY: "Delivery",
  ON_SITE: "On site",
};

export const VISIT_MARK_LABELS: Record<keyof VisitMarks, string> = {
  food: "Food",
  service: "Service",
  atmosphere: "Atmosphere",
};

const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function formatReviewDate(iso: string): string {
  return DATE.format(new Date(iso));
}

export const REVIEWS_ABOUT_OPTIONS: { value: ReviewsAbout; label: string }[] = [
  { value: "RESTAURANT", label: "Restaurants" },
  { value: "RIDER", label: "Riders" },
  { value: "PLATFORM", label: "The platform" },
];

export const REPORTS_TYPE_OPTIONS: { value: ReportsType; label: string }[] = [
  { value: "REVIEWS", label: "Reported reviews" },
  { value: "FEEDBACK", label: "Issues and improvements" },
];

export const AUTHOR_TYPE_LABELS: Record<FeedbackAuthorType, string> = {
  CUSTOMER: "Customer",
  VENDOR: "Restaurant",
  DRIVER: "Rider",
};

export const AUTHOR_TYPE_OPTIONS = (Object.keys(AUTHOR_TYPE_LABELS) as FeedbackAuthorType[]).map((value) => ({
  value,
  label: AUTHOR_TYPE_LABELS[value],
}));

export const FEEDBACK_KIND_LABELS: Record<FeedbackKind, string> = {
  REVIEW: "Review",
  ISSUE: "Issue",
  IMPROVEMENT: "Improvement",
};

export const FEEDBACK_KIND_OPTIONS = (["ISSUE", "IMPROVEMENT"] as FeedbackKind[]).map((value) => ({
  value,
  label: FEEDBACK_KIND_LABELS[value],
}));

export const FEEDBACK_TOPIC_LABELS: Record<FeedbackTopic, string> = {
  APP: "The app",
  ORDERS: "Orders",
  DELIVERY: "Delivery",
  PAYMENTS: "Payments",
  ACCOUNT: "Account",
  OTHER: "Something else",
};

export const FEEDBACK_TOPIC_OPTIONS = (Object.keys(FEEDBACK_TOPIC_LABELS) as FeedbackTopic[]).map((value) => ({
  value,
  label: FEEDBACK_TOPIC_LABELS[value],
}));

export const FEEDBACK_STATUS_LABELS: Record<FeedbackStatus, string> = {
  OPEN: "To review",
  RESOLVED: "Resolved",
  DISMISSED: "Dismissed",
};

export const FEEDBACK_STATUS_OPTIONS = (Object.keys(FEEDBACK_STATUS_LABELS) as FeedbackStatus[]).map((value) => ({
  value,
  label: FEEDBACK_STATUS_LABELS[value],
}));
