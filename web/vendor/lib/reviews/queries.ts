import { clientFetch } from "@/lib/api/client";
import { REVIEWS_PAGE_SIZE } from "./presentation";
import type { ReportReason } from "./report-reason";
import type { ReviewReply } from "./review-reply";
import type { VendorReviewList } from "./vendor-review-list";

export const REVIEWS_KEY = ["reviews"] as const;

export type ReviewsQuery = { rating: string; answered: string; page: number };

export function reviewsPath({ rating, answered, page }: ReviewsQuery): string {
  const params = new URLSearchParams({ page: String(page), size: String(REVIEWS_PAGE_SIZE) });
  if (rating !== "ALL") params.set("rating", rating);
  if (answered !== "ALL") params.set("answered", answered);
  return `/api/reviews?${params.toString()}`;
}

export const fetchReviews = (query: ReviewsQuery) => clientFetch<VendorReviewList>(reviewsPath(query));

export const replyToReview = (reviewId: string, body: string) =>
  clientFetch<ReviewReply>(`/api/reviews/${encodeURIComponent(reviewId)}/reply`, { method: "PUT", body: { body } });

export const reportReview = (reviewId: string, reason: ReportReason, details: string) =>
  clientFetch<void>(`/api/reviews/${encodeURIComponent(reviewId)}/report`, {
    method: "POST",
    body: { reason, details: details.trim() === "" ? null : details.trim() },
  });
