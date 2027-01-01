"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Plus, Ticket } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { CouponFormDialog } from "@/components/promotions/coupon-form-dialog";
import { OfferActions } from "@/components/promotions/offer-actions";
import { OfferStatusBadge } from "@/components/promotions/offer-status-badge";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { OFFERS_PAGE_SIZE, OFFER_STATUS_OPTIONS, describeDiscount, describeWindow, formatFcfa } from "@/lib/promotions/presentation";
import { COUPONS_KEY, actOnOffer, fetchCoupons } from "@/lib/promotions/queries";
import type { Coupon } from "@/lib/promotions/coupon";
import type { OfferStatus } from "@/lib/promotions/offer-status";
import { ApiError } from "@/types/api-error";

export function CouponsPage() {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [status, setStatus] = useState<OfferStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [editing, setEditing] = useState<Coupon | "new" | null>(null);

  const query = { status, search: debouncedSearch, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...COUPONS_KEY, query],
    queryFn: () => fetchCoupons(query),
    placeholderData: keepPreviousData,
  });
  const coupons = data?.items ?? [];

  const act = useMutation({
    mutationFn: ({ id, action }: { id: string; action: string }) => actOnOffer("coupons", id, action),
    onSuccess: async () => {
      toast.success("Done.");
      await queryClient.invalidateQueries({ queryKey: COUPONS_KEY });
    },
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "That did not work."),
  });

  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (search.trim() ? 1 : 0);

  function reset<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(0);
    };
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Coupons"
        description="Codes your customers type at checkout. Each code can be limited by customer and in total."
        actions={
          can("PROMOTION_MANAGE") ? (
            <Button size="sm" onClick={() => setEditing("new")}>
              <Plus className="size-4" />
              New coupon
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={reset(setSearch)} placeholder="Code" label="Search coupons" />}
        activeCount={activeCount}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} coupons` : undefined}
      >
        <FilterSelect label="Status" allLabel="Any status" value={status} options={OFFER_STATUS_OPTIONS} onChange={reset(setStatus)} />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}

      {isError ? <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} /> : null}

      {data && coupons.length === 0 ? <EmptyState icon={Ticket} title="No coupon found" description="Create one, or change the filters." /> : null}

      {coupons.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {coupons.map((coupon) => (
            <li key={coupon.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
              <header className="flex flex-wrap items-center gap-2">
                <h2 className="font-mono text-sm font-semibold">{coupon.code}</h2>
                <OfferStatusBadge status={coupon.status} />
              </header>
              <p className="text-sm">
                {describeDiscount(coupon.kind, coupon.value)}
                {coupon.minimumOrder ? ` from ${formatFcfa(coupon.minimumOrder)} of food` : ""}
              </p>
              <p className="text-xs text-muted-foreground">
                {describeWindow(coupon.validFrom, coupon.validUntil)}
              </p>
              <p className="text-xs text-muted-foreground">
                Used {coupon.uses}
                {coupon.usageLimitTotal ? ` of ${coupon.usageLimitTotal}` : ""} {coupon.uses === 1 ? "time" : "times"}, {formatFcfa(coupon.amountGiven)} taken off your sales
              </p>
              {coupon.rejectionReason ? (
                <p className="rounded-xl border border-destructive/30 bg-destructive/5 p-3 text-sm">Naddina refused it: {coupon.rejectionReason}</p>
              ) : null}
              {coupon.pausedByPlatform ? (
                <p className="rounded-xl border bg-muted p-3 text-sm">
                  Naddina paused it. Contact us to put it back.
                  {coupon.pauseReason ? ` Reason: ${coupon.pauseReason}` : null}
                </p>
              ) : null}
              <OfferActions
                pausedByPlatform={coupon.pausedByPlatform}
                status={coupon.status}
                canManage={can("PROMOTION_MANAGE")}
                onAct={(action) => act.mutate({ id: coupon.id, action })}
                onEdit={() => setEditing(coupon)}
              />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > OFFERS_PAGE_SIZE ? (
        <PaginationBar page={page} size={OFFERS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {editing ? <CouponFormDialog key={editing === "new" ? "new" : editing.id} coupon={editing === "new" ? null : editing} onClose={() => setEditing(null)} /> : null}
    </div>
  );
}
