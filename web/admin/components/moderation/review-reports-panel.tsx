"use client";

import { useState, type ReactNode } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Flag } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { ResolveReportDialog } from "@/components/moderation/resolve-report-dialog";
import { StarRating } from "@/components/moderation/star-rating";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import {
  REPORT_REASON_LABELS,
  REPORT_STATUS_LABELS,
  REPORT_STATUS_OPTIONS,
  REVIEWS_PAGE_SIZE,
  formatReviewDate,
} from "@/lib/reviews/presentation";
import { REPORTS_KEY, fetchReports } from "@/lib/reviews/queries";
import type { ReportResolution } from "@/lib/reviews/report-resolution";
import type { ReportStatus } from "@/lib/reviews/report-status";
import type { ReviewReport } from "@/lib/reviews/review-report";
import { ApiError } from "@/types/api-error";

export function ReviewReportsPanel({ typeSelect }: { typeSelect: ReactNode }) {
  const { can } = useAuth();
  const canModerate = can("REVIEW_MODERATE");
  const [status, setStatus] = useState<ReportStatus | typeof ALL_OPTIONS>("OPEN");
  const [page, setPage] = useState(0);
  const [handling, setHandling] = useState<{ report: ReviewReport; resolution: ReportResolution } | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...REPORTS_KEY, status, page],
    queryFn: () => fetchReports(status, page),
    placeholderData: keepPreviousData,
  });
  const reports = data?.items ?? [];

  return (
    <div className="flex flex-1 flex-col gap-5">
      <FilterBar
        leading={typeSelect}
        activeCount={status !== "OPEN" ? 1 : 0}
        onClear={() => {
          setStatus("OPEN");
          setPage(0);
        }}
        summary={data ? `${data.total} reports` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All reports"
          value={status}
          options={REPORT_STATUS_OPTIONS}
          onChange={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? <Skeleton className="h-32 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && reports.length === 0 ? (
        <EmptyState
          icon={Flag}
          title={status === "OPEN" ? "Nothing to review" : "No report found"}
          description={status === "OPEN" ? "New reports appear here as customers and restaurants send them." : "No report matches this status."}
        />
      ) : null}

      {reports.length > 0 ? (
        <ul className="flex flex-col gap-3">
          {reports.map((report) => (
            <li key={report.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
              <header className="flex flex-wrap items-center gap-2">
                <Badge variant={report.status === "OPEN" ? "destructive" : "secondary"}>{REPORT_STATUS_LABELS[report.status]}</Badge>
                <span className="text-sm font-medium">{REPORT_REASON_LABELS[report.reason]}</span>
                <span className="text-xs text-muted-foreground">
                  reported by a {report.reporterType === "VENDOR" ? "restaurant" : "customer"} · {formatReviewDate(report.createdAt)}
                </span>
              </header>

              {report.details ? <p className="text-sm text-muted-foreground">&ldquo;{report.details}&rdquo;</p> : null}

              <div className="rounded-xl bg-muted/60 p-3">
                <div className="mb-1 flex flex-wrap items-center gap-2 text-sm">
                  <span className="font-medium">{report.reviewerName}</span>
                  <span className="text-muted-foreground">on {report.businessName}</span>
                  <StarRating value={report.rating} className="ml-auto" />
                </div>
                <p className="text-sm">{report.comment ?? "No comment."}</p>
                {report.reviewHidden ? <p className="mt-1 text-xs text-muted-foreground">This review is hidden.</p> : null}
              </div>

              {report.resolutionNote ? <p className="text-xs text-muted-foreground">Note: {report.resolutionNote}</p> : null}

              {canModerate && report.status === "OPEN" ? (
                <footer className="flex flex-wrap gap-2">
                  <Button size="sm" variant="destructive" onClick={() => setHandling({ report, resolution: "HIDE_REVIEW" })}>
                    Hide review
                  </Button>
                  <Button size="sm" variant="outline" onClick={() => setHandling({ report, resolution: "DISMISS" })}>
                    Dismiss report
                  </Button>
                </footer>
              ) : null}
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > REVIEWS_PAGE_SIZE ? (
        <PaginationBar page={page} size={REVIEWS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {handling ? (
        <ResolveReportDialog
          key={`${handling.report.id}-${handling.resolution}`}
          report={handling.report}
          resolution={handling.resolution}
          onClose={() => setHandling(null)}
        />
      ) : null}
    </div>
  );
}
