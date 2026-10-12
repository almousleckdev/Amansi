"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Star } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { RatingSummaryCard } from "@/components/reviews/rating-summary-card";
import { ReplyDialog } from "@/components/reviews/reply-dialog";
import { ReportDialog } from "@/components/reviews/report-dialog";
import { ReviewCard } from "@/components/reviews/review-card";
import { RATING_OPTIONS, REPLY_OPTIONS, REVIEWS_PAGE_SIZE } from "@/lib/reviews/presentation";
import { REVIEWS_KEY, fetchReviews } from "@/lib/reviews/queries";
import type { VendorReview } from "@/lib/reviews/vendor-review";
import { ApiError } from "@/types/api-error";

export function ReviewsPage() {
  const { can } = useAuth();
  const canRespond = can("REVIEW_RESPOND");
  const [rating, setRating] = useState<string>(ALL_OPTIONS);
  const [answered, setAnswered] = useState<string>(ALL_OPTIONS);
  const [page, setPage] = useState(0);
  const [replying, setReplying] = useState<VendorReview | null>(null);
  const [reporting, setReporting] = useState<VendorReview | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...REVIEWS_KEY, rating, answered, page],
    queryFn: () => fetchReviews({ rating, answered, page }),
    placeholderData: keepPreviousData,
  });

  const activeCount = (rating !== ALL_OPTIONS ? 1 : 0) + (answered !== ALL_OPTIONS ? 1 : 0);
  const reviews = data?.reviews.items ?? [];

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Customer reviews"
        description="What customers say about your restaurant. Answer them in public, and report the ones that break Naddina's rules."
      />

      {data ? <RatingSummaryCard summary={data.summary} /> : null}

      <FilterBar
        activeCount={activeCount}
        onClear={() => {
          setRating(ALL_OPTIONS);
          setAnswered(ALL_OPTIONS);
          setPage(0);
        }}
        summary={data ? `${data.reviews.total} reviews` : undefined}
      >
        <FilterSelect
          label="Rating"
          allLabel="Any rating"
          value={rating}
          options={RATING_OPTIONS}
          onChange={(value) => {
            setRating(value);
            setPage(0);
          }}
        />
        <FilterSelect
          label="Reply"
          allLabel="Any reply status"
          value={answered}
          options={REPLY_OPTIONS}
          onChange={(value) => {
            setAnswered(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-28 w-full rounded-2xl" />
          <Skeleton className="h-28 w-full rounded-2xl" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && reviews.length === 0 ? (
        <EmptyState
          icon={Star}
          title={activeCount > 0 ? "No review matches these filters" : "No review yet"}
          description={activeCount > 0 ? "Try another rating or reply status." : "Reviews appear here after customers rate a delivered order."}
        />
      ) : null}

      {reviews.length > 0 ? (
        <ul className="flex flex-col gap-3">
          {reviews.map((review) => (
            <li key={review.id}>
              <ReviewCard review={review} canRespond={canRespond} onReply={setReplying} onReport={setReporting} />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.reviews.total > REVIEWS_PAGE_SIZE ? (
        <PaginationBar page={page} size={REVIEWS_PAGE_SIZE} total={data.reviews.total} onPageChange={setPage} />
      ) : null}

      {replying ? <ReplyDialog key={replying.id} review={replying} onClose={() => setReplying(null)} /> : null}
      {reporting ? <ReportDialog key={reporting.id} review={reporting} onClose={() => setReporting(null)} /> : null}
    </div>
  );
}
