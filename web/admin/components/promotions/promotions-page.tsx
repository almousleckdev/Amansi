"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Megaphone, Plus } from "lucide-react";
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
import { OfferActions } from "@/components/promotions/offer-actions";
import { OfferStatusBadge } from "@/components/promotions/offer-status-badge";
import { PromotionFormDialog } from "@/components/promotions/promotion-form-dialog";
import { PauseOfferDialog } from "@/components/promotions/pause-offer-dialog";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { formatFcfa } from "@/lib/settings/presentation";
import {
  FUNDING_LABELS,
  FUNDING_OPTIONS,
  OFFERS_PAGE_SIZE,
  OFFER_STATUS_OPTIONS,
  OWNER_LABELS,
  OWNER_OPTIONS,
  describeCoverage,
  describeDiscount,
  describeWindow,
} from "@/lib/promotions/presentation";
import { PROMOTIONS_KEY, actOnOffer, fetchPromotions } from "@/lib/promotions/queries";
import type { FundingParty } from "@/lib/promotions/funding-party";
import type { OfferOwner } from "@/lib/promotions/offer-owner";
import type { OfferStatus } from "@/lib/promotions/offer-status";
import type { Promotion } from "@/lib/promotions/promotion";
import { ApiError } from "@/types/api-error";

export function PromotionsPage() {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [status, setStatus] = useState<OfferStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [owner, setOwner] = useState<OfferOwner | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [funding, setFunding] = useState<FundingParty | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [editing, setEditing] = useState<Promotion | "new" | null>(null);
  const [pausing, setPausing] = useState<Promotion | null>(null);

  const query = { status, owner, funding, search: debouncedSearch, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...PROMOTIONS_KEY, query],
    queryFn: () => fetchPromotions(query),
    placeholderData: keepPreviousData,
  });
  const promotions = data?.items ?? [];

  const act = useMutation({
    mutationFn: ({ id, action }: { id: string; action: string }) => actOnOffer("promotions", id, action),
    onSuccess: async () => {
      toast.success("Done.");
      await queryClient.invalidateQueries({ queryKey: PROMOTIONS_KEY });
    },
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "That did not work."),
  });

  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (owner !== ALL_OPTIONS ? 1 : 0) + (funding !== ALL_OPTIONS ? 1 : 0) + (search.trim() ? 1 : 0);

  function reset<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(0);
    };
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Promotions"
        description="Discounts that apply by themselves when an order qualifies. Restaurants publish their own, up to 70 %. You can pause any of them with a reason."
        actions={
          can("PROMOTION_MANAGE") ? (
            <Button size="sm" onClick={() => setEditing("new")}>
              <Plus className="size-4" />
              New promotion
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={reset(setSearch)} placeholder="Promotion or restaurant" label="Search promotions" />}
        activeCount={activeCount}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setOwner(ALL_OPTIONS);
          setFunding(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} promotions` : undefined}
      >
        <FilterSelect label="Status" allLabel="Any status" value={status} options={OFFER_STATUS_OPTIONS} onChange={reset(setStatus)} />
        <FilterSelect label="Made by" allLabel="Anyone" value={owner} options={OWNER_OPTIONS} onChange={reset(setOwner)} />
        <FilterSelect label="Paid by" allLabel="Anyone" value={funding} options={FUNDING_OPTIONS} onChange={reset(setFunding)} />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}

      {isError ? <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} /> : null}

      {data && promotions.length === 0 ? (
        <EmptyState icon={Megaphone} title="No promotion found" description="Create one, or change the filters." />
      ) : null}

      {promotions.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {promotions.map((promotion) => (
            <li key={promotion.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
              <header className="flex flex-wrap items-center gap-2">
                <h2 className="text-sm font-semibold">{promotion.name}</h2>
                <OfferStatusBadge status={promotion.status} />
                <span className="ml-auto text-xs text-muted-foreground">
                  {promotion.owner === "VENDOR" ? (promotion.businessName ?? OWNER_LABELS.VENDOR) : OWNER_LABELS.PLATFORM}
                </span>
              </header>
              <p className="text-sm">
                {describeDiscount(promotion.kind, promotion.value, promotion.target)}
                {promotion.minimumOrder ? ` from ${formatFcfa(promotion.minimumOrder)} of food` : ""}
                {promotion.audience === "NEW_CUSTOMERS" ? ", new customers only" : ""}
              </p>
              {describeCoverage(promotion) ? <p className="text-xs text-muted-foreground">{describeCoverage(promotion)}</p> : null}
              <p className="text-xs text-muted-foreground">
                {describeWindow(promotion.validFrom, promotion.validUntil)} · {FUNDING_LABELS[promotion.funding]}
              </p>
              <p className="text-xs text-muted-foreground">
                Used {promotion.uses} {promotion.uses === 1 ? "time" : "times"}, {formatFcfa(promotion.amountGiven)} given
              </p>
              {promotion.status === "PAUSED" && promotion.pauseReason ? (
                <p className="rounded-xl border border-destructive/30 bg-destructive/5 p-3 text-sm">Paused by Naddina: {promotion.pauseReason}</p>
              ) : null}
              {promotion.rejectionReason ? (
                <p className="rounded-xl border border-destructive/30 bg-destructive/5 p-3 text-sm">Refused: {promotion.rejectionReason}</p>
              ) : null}
              <OfferActions
                status={promotion.status}
                owner={promotion.owner}
                canManage={can("PROMOTION_MANAGE")}
                onAct={(action) => act.mutate({ id: promotion.id, action })}
                onEdit={() => setEditing(promotion)}
                onPauseWithReason={() => setPausing(promotion)}
              />
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > OFFERS_PAGE_SIZE ? (
        <PaginationBar page={page} size={OFFERS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {editing ? (
        <PromotionFormDialog key={editing === "new" ? "new" : editing.id} promotion={editing === "new" ? null : editing} onClose={() => setEditing(null)} />
      ) : null}
      {pausing ? (
        <PauseOfferDialog resource="promotions" id={pausing.id} title={pausing.name} queryKey={PROMOTIONS_KEY} onClose={() => setPausing(null)} />
      ) : null}
    </div>
  );
}
