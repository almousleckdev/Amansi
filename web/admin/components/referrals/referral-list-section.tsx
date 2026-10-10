"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { UserPlus } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { REFERRALS_PAGE_SIZE, REFERRAL_STATUS_OPTIONS } from "@/lib/referrals/presentation";
import { REFERRALS_KEY, fetchReferrals, rejectReferral } from "@/lib/referrals/queries";
import type { AdminReferral } from "@/lib/referrals/admin-referral";
import type { ReferralStatus } from "@/lib/referrals/referral-status";
import { ApiError } from "@/types/api-error";
import { ReasonDialog } from "./reason-dialog";
import { ReferralCard } from "./referral-card";
import { ReferralDetailSheet } from "./referral-detail-sheet";

export function ReferralListSection() {
  const { can } = useAuth();
  const [status, setStatus] = useState<ReferralStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [page, setPage] = useState(0);
  const [viewing, setViewing] = useState<AdminReferral | null>(null);
  const [rejecting, setRejecting] = useState<AdminReferral | null>(null);
  const query = { status, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...REFERRALS_KEY, query],
    queryFn: () => fetchReferrals(query),
    placeholderData: keepPreviousData,
  });
  const referrals = data?.items ?? [];

  return (
    <div className="flex flex-col gap-4">
      <FilterBar
        activeCount={status !== ALL_OPTIONS ? 1 : 0}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setPage(0);
        }}
        summary={data ? `${data.total} referrals` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="Any status"
          value={status}
          options={REFERRAL_STATUS_OPTIONS}
          onChange={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}
      {isError ? <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} /> : null}
      {data && referrals.length === 0 ? (
        <EmptyState icon={UserPlus} title="No referral found" description="Referrals appear here when a customer joins through an invitation." />
      ) : null}

      {referrals.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2" aria-label="Referrals">
          {referrals.map((referral) => (
            <ReferralCard
              key={referral.id}
              referral={referral}
              canManage={can("REFERRAL_MANAGE")}
              onDetails={() => setViewing(referral)}
              onReject={() => setRejecting(referral)}
            />
          ))}
        </ul>
      ) : null}

      {data && data.total > REFERRALS_PAGE_SIZE ? <PaginationBar page={page} size={REFERRALS_PAGE_SIZE} total={data.total} onPageChange={setPage} /> : null}

      <ReferralDetailSheet referral={viewing} canManage={can("REFERRAL_MANAGE")} onClose={() => setViewing(null)} />
      {rejecting ? (
        <ReasonDialog
          title="Reject this referral"
          description="It will never qualify and no reward will be given. The reason is kept in the audit log."
          confirmLabel="Reject referral"
          successMessage="The referral was rejected."
          perform={(reason) => rejectReferral(rejecting.id, reason)}
          onClose={() => setRejecting(null)}
        />
      ) : null}
    </div>
  );
}
