import type { ReportReason } from "./report-reason";

export const REVIEWS_PAGE_SIZE = 10;

export const REPORT_REASON_LABELS: Record<ReportReason, string> = {
  SPAM: "Spam or advertising",
  OFFENSIVE: "Offensive or abusive",
  FAKE: "Not a real customer",
  PRIVACY: "Shares private information",
  OTHER: "Something else",
};

export const REPORT_REASONS = Object.keys(REPORT_REASON_LABELS) as ReportReason[];

export const RATING_OPTIONS = [5, 4, 3, 2, 1].map((value) => ({
  value: String(value),
  label: value === 1 ? "1 star" : `${value} stars`,
}));

export const REPLY_OPTIONS = [
  { value: "false", label: "Waiting for a reply" },
  { value: "true", label: "Answered" },
];

const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function formatReviewDate(iso: string): string {
  return DATE.format(new Date(iso));
}
