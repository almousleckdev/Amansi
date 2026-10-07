import { clientFetch } from "@/lib/api/client";
import { REVIEWS_PAGE_SIZE } from "./presentation";
import type { AdminReview } from "./admin-review";
import type { Paged } from "./paged";
import type { PlatformFeedback } from "./platform-feedback";
import type { ReportResolution } from "./report-resolution";
import type { ReportStatus } from "./report-status";
import type { ReviewReport } from "./review-report";
import type { ReviewsQuery } from "./reviews-query";
import type { FeedbackQuery } from "./feedback-query";

export const REVIEWS_KEY = ["moderation", "reviews"] as const;

export const REPORTS_KEY = ["moderation", "reports"] as const;

export const FEEDBACK_KEY = ["moderation", "feedback"] as const;

export function reviewsPath({ visibility, rating, search, reportedOnly, riderOnly, range, page }: ReviewsQuery): string {
  const params = new URLSearchParams({ page: String(page), size: String(REVIEWS_PAGE_SIZE) });
  if (visibility !== "ALL") params.set("visibility", visibility);
  if (rating !== "ALL") params.set("rating", rating);
  if (search.trim()) params.set("search", search.trim());
  if (reportedOnly) params.set("reportedOnly", "true");
  if (riderOnly) params.set("riderOnly", "true");
  if (range.from) params.set("from", range.from);
  if (range.to) params.set("to", range.to);
  return `/api/reviews?${params.toString()}`;
}

export const fetchReviews = (query: ReviewsQuery) => clientFetch<Paged<AdminReview>>(reviewsPath(query));

export const hideReview = (reviewId: string, reason: string) =>
  clientFetch<void>(`/api/reviews/${encodeURIComponent(reviewId)}/hide`, { method: "POST", body: { reason } });

export const restoreReview = (reviewId: string) =>
  clientFetch<void>(`/api/reviews/${encodeURIComponent(reviewId)}/restore`, { method: "POST" });

export function reportsPath(status: ReportStatus | "ALL", page: number): string {
  const params = new URLSearchParams({ page: String(page), size: String(REVIEWS_PAGE_SIZE) });
  if (status !== "ALL") params.set("status", status);
  return `/api/review-reports?${params.toString()}`;
}

export const fetchReports = (status: ReportStatus | "ALL", page: number) =>
  clientFetch<Paged<ReviewReport>>(reportsPath(status, page));

export const resolveReport = (reportId: string, resolution: ReportResolution, note: string) =>
  clientFetch<void>(`/api/review-reports/${encodeURIComponent(reportId)}/resolve`, {
    method: "POST",
    body: { resolution, note: note.trim() === "" ? null : note.trim() },
  });

export function feedbackPath({ kinds, authorType, status, topic, rating, search, range, page }: FeedbackQuery): string {
  const params = new URLSearchParams({ page: String(page), size: String(REVIEWS_PAGE_SIZE) });
  for (const kind of kinds) params.append("kinds", kind);
  if (authorType !== "ALL") params.set("authorType", authorType);
  if (status !== "ALL") params.set("status", status);
  if (topic !== "ALL") params.set("topic", topic);
  if (rating !== "ALL") params.set("rating", rating);
  if (search.trim()) params.set("search", search.trim());
  if (range.from) params.set("from", range.from);
  if (range.to) params.set("to", range.to);
  return `/api/feedback?${params.toString()}`;
}

export const fetchFeedback = (query: FeedbackQuery) => clientFetch<Paged<PlatformFeedback>>(feedbackPath(query));

export const closeFeedback = (id: string, outcome: "RESOLVED" | "DISMISSED", note: string) =>
  clientFetch<void>(`/api/feedback/${encodeURIComponent(id)}/close`, {
    method: "POST",
    body: { outcome, note: note.trim() === "" ? null : note.trim() },
  });
