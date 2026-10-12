"use client";

import { useState, type ReactNode } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { MessageSquare } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { DateRangeFilter } from "@/components/filters/date-range-filter";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { CloseFeedbackDialog } from "@/components/moderation/close-feedback-dialog";
import { PlatformFeedbackCard } from "@/components/moderation/platform-feedback-card";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { EMPTY_DATE_RANGE, isDateRangeActive, isDateRangeValid } from "@/lib/filters/date-range";
import {
  AUTHOR_TYPE_OPTIONS,
  FEEDBACK_KIND_OPTIONS,
  FEEDBACK_STATUS_OPTIONS,
  FEEDBACK_TOPIC_OPTIONS,
  RATING_OPTIONS,
  REVIEWS_PAGE_SIZE,
} from "@/lib/reviews/presentation";
import { FEEDBACK_KEY, fetchFeedback } from "@/lib/reviews/queries";
import type { FeedbackAuthorType } from "@/lib/reviews/feedback-author-type";
import type { FeedbackKind } from "@/lib/reviews/feedback-kind";
import type { FeedbackStatus } from "@/lib/reviews/feedback-status";
import type { FeedbackTopic } from "@/lib/reviews/feedback-topic";
import type { PlatformFeedback } from "@/lib/reviews/platform-feedback";
import { ApiError } from "@/types/api-error";

type PlatformFeedbackPanelProps = {
  mode: "REVIEWS" | "REPORTS";
  leading: ReactNode;
};

export function PlatformFeedbackPanel({ mode, leading }: PlatformFeedbackPanelProps) {
  const { can } = useAuth();
  const canModerate = can("REVIEW_MODERATE");
  const reviewsMode = mode === "REVIEWS";
  const [kind, setKind] = useState<FeedbackKind | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [authorType, setAuthorType] = useState<FeedbackAuthorType | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [status, setStatus] = useState<FeedbackStatus | typeof ALL_OPTIONS>(reviewsMode ? ALL_OPTIONS : "OPEN");
  const [topic, setTopic] = useState<FeedbackTopic | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [rating, setRating] = useState<string>(ALL_OPTIONS);
  const [range, setRange] = useState(EMPTY_DATE_RANGE);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [closing, setClosing] = useState<{ feedback: PlatformFeedback; outcome: "RESOLVED" | "DISMISSED" } | null>(null);

  const kinds: FeedbackKind[] = reviewsMode ? ["REVIEW"] : kind === ALL_OPTIONS ? ["ISSUE", "IMPROVEMENT"] : [kind];
  const query = { kinds, authorType, status, topic, rating, search: debouncedSearch, range, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...FEEDBACK_KEY, query],
    queryFn: () => fetchFeedback(query),
    placeholderData: keepPreviousData,
    enabled: isDateRangeValid(range),
  });
  const items = data?.items ?? [];

  const defaultStatus = reviewsMode ? ALL_OPTIONS : "OPEN";
  const activeCount =
    (kind !== ALL_OPTIONS ? 1 : 0) +
    (authorType !== ALL_OPTIONS ? 1 : 0) +
    (status !== defaultStatus ? 1 : 0) +
    (topic !== ALL_OPTIONS ? 1 : 0) +
    (rating !== ALL_OPTIONS ? 1 : 0) +
    (isDateRangeActive(range) ? 1 : 0) +
    (search.trim() !== "" ? 1 : 0);

  function reset<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(0);
    };
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <FilterBar
        leading={leading}
        search={
          <SearchField
            value={search}
            onChange={reset(setSearch)}
            placeholder="Name or message"
            label="Search feedback"
          />
        }
        activeCount={activeCount}
        onClear={() => {
          setKind(ALL_OPTIONS);
          setAuthorType(ALL_OPTIONS);
          setStatus(defaultStatus);
          setTopic(ALL_OPTIONS);
          setRating(ALL_OPTIONS);
          setRange(EMPTY_DATE_RANGE);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} ${reviewsMode ? "reviews" : "items"}` : undefined}
      >
        <FilterSelect label="From" allLabel="Everyone" value={authorType} options={AUTHOR_TYPE_OPTIONS} onChange={reset(setAuthorType)} />
        {reviewsMode ? (
          <FilterSelect label="Rating" allLabel="Any rating" value={rating} options={RATING_OPTIONS} onChange={reset(setRating)} />
        ) : (
          <>
            <FilterSelect label="Type" allLabel="Issues and improvements" value={kind} options={FEEDBACK_KIND_OPTIONS} onChange={reset(setKind)} />
            <FilterSelect label="Status" allLabel="All statuses" value={status} options={FEEDBACK_STATUS_OPTIONS} onChange={reset(setStatus)} />
          </>
        )}
        <FilterSelect label="Topic" allLabel="Any topic" value={topic} options={FEEDBACK_TOPIC_OPTIONS} onChange={reset(setTopic)} />
        <DateRangeFilter label="Sent" value={range} onChange={reset(setRange)} />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && items.length === 0 ? (
        <EmptyState
          icon={MessageSquare}
          title={reviewsMode ? "No review of the platform yet" : "Nothing to look at"}
          description={
            reviewsMode
              ? "Customers, restaurants and riders can rate Naddina from their apps."
              : "Issues and ideas sent from the apps appear here."
          }
        />
      ) : null}

      {items.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {items.map((feedback) => (
            <li key={feedback.id}>
              <PlatformFeedbackCard
                feedback={feedback}
                canModerate={canModerate}
                onClose={(target, outcome) => setClosing({ feedback: target, outcome })}
              />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > REVIEWS_PAGE_SIZE ? (
        <PaginationBar page={page} size={REVIEWS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {closing ? (
        <CloseFeedbackDialog
          key={`${closing.feedback.id}-${closing.outcome}`}
          feedback={closing.feedback}
          outcome={closing.outcome}
          onClose={() => setClosing(null)}
        />
      ) : null}
    </div>
  );
}
