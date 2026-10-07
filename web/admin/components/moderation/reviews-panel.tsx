"use client";

import { useState, type ReactNode } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Star } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { DateRangeFilter } from "@/components/filters/date-range-filter";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { HideReviewDialog } from "@/components/moderation/hide-review-dialog";
import { ReviewModerationCard } from "@/components/moderation/review-moderation-card";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { EMPTY_DATE_RANGE, isDateRangeActive, isDateRangeValid } from "@/lib/filters/date-range";
import { RATING_OPTIONS, REVIEWS_PAGE_SIZE, VISIBILITY_OPTIONS } from "@/lib/reviews/presentation";
import { REPORTS_KEY, REVIEWS_KEY, fetchReviews, restoreReview } from "@/lib/reviews/queries";
import type { AdminReview } from "@/lib/reviews/admin-review";
import type { ReviewsAbout } from "@/lib/reviews/reviews-about";
import { ApiError } from "@/types/api-error";

const REPORTED_OPTIONS = [{ value: "true", label: "With open reports" }];

type ReviewsPanelProps = {
  about: ReviewsAbout;
  aboutSelect: ReactNode;
};

export function ReviewsPanel({ about, aboutSelect }: ReviewsPanelProps) {
  const { can } = useAuth();
  const canModerate = can("REVIEW_MODERATE");
  const queryClient = useQueryClient();
  const [visibility, setVisibility] = useState<string>(ALL_OPTIONS);
  const [rating, setRating] = useState<string>(ALL_OPTIONS);
  const [reported, setReported] = useState<string>(ALL_OPTIONS);
  const [range, setRange] = useState(EMPTY_DATE_RANGE);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [hiding, setHiding] = useState<AdminReview | null>(null);

  const query = {
    visibility,
    rating,
    search: debouncedSearch,
    reportedOnly: reported === "true",
    riderOnly: about === "RIDER",
    range,
    page,
  };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...REVIEWS_KEY, query],
    queryFn: () => fetchReviews(query),
    placeholderData: keepPreviousData,
    enabled: isDateRangeValid(range),
  });

  const restore = useMutation({
    mutationFn: (review: AdminReview) => restoreReview(review.id),
    onSuccess: async () => {
      toast.success("Review restored.");
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: REVIEWS_KEY }),
        queryClient.invalidateQueries({ queryKey: REPORTS_KEY }),
      ]);
    },
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "Could not restore the review."),
  });

  const activeCount =
    (visibility !== ALL_OPTIONS ? 1 : 0) +
    (rating !== ALL_OPTIONS ? 1 : 0) +
    (reported !== ALL_OPTIONS ? 1 : 0) +
    (isDateRangeActive(range) ? 1 : 0) +
    (search.trim() !== "" ? 1 : 0);
  const reviews = data?.items ?? [];

  return (
    <div className="flex flex-1 flex-col gap-5">
      <FilterBar
        search={
          <SearchField
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(0);
            }}
            placeholder="Restaurant, customer or comment"
            label="Search reviews"
          />
        }
        leading={aboutSelect}
        activeCount={activeCount}
        onClear={() => {
          setVisibility(ALL_OPTIONS);
          setRating(ALL_OPTIONS);
          setReported(ALL_OPTIONS);
          setRange(EMPTY_DATE_RANGE);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} reviews` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="Visible and hidden"
          value={visibility}
          options={VISIBILITY_OPTIONS}
          onChange={(value) => {
            setVisibility(value);
            setPage(0);
          }}
        />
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
          label="Reports"
          allLabel="Reported or not"
          value={reported}
          options={REPORTED_OPTIONS}
          onChange={(value) => {
            setReported(value);
            setPage(0);
          }}
        />
        <DateRangeFilter
          label="Written"
          value={range}
          onChange={(value) => {
            setRange(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-32 w-full rounded-2xl" />
          <Skeleton className="h-32 w-full rounded-2xl" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && reviews.length === 0 ? (
        <EmptyState icon={Star} title="No review found" description="Nothing matches the current filters." />
      ) : null}

      {reviews.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {reviews.map((review) => (
            <li key={review.id}>
              <ReviewModerationCard
                review={review}
                about={about}
                canModerate={canModerate}
                onHide={setHiding}
                onRestore={(target) => restore.mutate(target)}
              />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > REVIEWS_PAGE_SIZE ? (
        <PaginationBar page={page} size={REVIEWS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {hiding ? <HideReviewDialog key={hiding.id} review={hiding} onClose={() => setHiding(null)} /> : null}
    </div>
  );
}
