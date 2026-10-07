"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { LifeBuoy } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useDrivers } from "@/components/deliveries/use-driver-names";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { SUPPORT_CATEGORY_LABELS, SUPPORT_PAGE_SIZE, SUPPORT_STATUS_LABELS, SUPPORT_STATUS_OPTIONS } from "@/lib/support/presentation";
import { SUPPORT_KEY, fetchSupportRequests, resolveSupportRequest } from "@/lib/support/queries";
import type { SupportStatus } from "@/lib/support/support-status";
import { ApiError } from "@/types/api-error";

export function SupportPage() {
  const { can } = useAuth();
  const canManage = can("SUPPORT_MANAGE");
  const queryClient = useQueryClient();
  const { nameOf } = useDrivers();
  const [status, setStatus] = useState<SupportStatus | typeof ALL_OPTIONS>("OPEN");
  const [page, setPage] = useState(0);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...SUPPORT_KEY, status, page],
    queryFn: () => fetchSupportRequests(status, page),
    placeholderData: keepPreviousData,
    refetchInterval: 30_000,
  });
  const requests = data?.items ?? [];

  const resolve = useMutation({
    mutationFn: (id: string) => resolveSupportRequest(id),
    onSuccess: async () => {
      toast.success("Marked as resolved.");
      await queryClient.invalidateQueries({ queryKey: SUPPORT_KEY });
    },
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "Could not resolve this request."),
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Support" description="Problems that riders report from the app during their deliveries." />

      <FilterBar
        activeCount={status !== "OPEN" ? 1 : 0}
        onClear={() => {
          setStatus("OPEN");
          setPage(0);
        }}
        summary={data ? `${data.total} requests` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All requests"
          value={status}
          options={SUPPORT_STATUS_OPTIONS}
          onChange={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && requests.length === 0 ? (
        <EmptyState
          icon={LifeBuoy}
          title={status === "OPEN" ? "Nothing to handle" : "No request found"}
          description="Requests from riders appear here as soon as they send them."
        />
      ) : null}

      {requests.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {requests.map((request) => (
            <li key={request.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
              <header className="flex flex-wrap items-center gap-2">
                <Badge variant={request.category === "ACCIDENT" ? "destructive" : "secondary"}>
                  {SUPPORT_CATEGORY_LABELS[request.category]}
                </Badge>
                <span className="text-sm font-medium">{nameOf(request.driverId)}</span>
                <span className="text-xs text-muted-foreground">{new Date(request.createdAt).toLocaleString()}</span>
                <Badge variant={request.status === "OPEN" ? "default" : "outline"} className="ml-auto">
                  {SUPPORT_STATUS_LABELS[request.status]}
                </Badge>
              </header>
              <p className="text-sm">{request.message}</p>
              {canManage && request.status === "OPEN" ? (
                <footer>
                  <Button size="sm" onClick={() => resolve.mutate(request.id)} disabled={resolve.isPending}>
                    Mark resolved
                  </Button>
                </footer>
              ) : null}
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > SUPPORT_PAGE_SIZE ? (
        <PaginationBar page={page} size={SUPPORT_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}
    </div>
  );
}
