"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Plus, Rocket } from "lucide-react";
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
import { CampaignFormDialog } from "@/components/promotions/campaign-form-dialog";
import { CampaignOverviewTiles } from "@/components/promotions/campaign-overview-tiles";
import { FeastCalendar } from "@/components/promotions/feast-calendar";
import { LowPriceSetting } from "@/components/promotions/low-price-setting";
import { OfferStatusBadge } from "@/components/promotions/offer-status-badge";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { formatFcfa } from "@/lib/settings/presentation";
import {
  CAMPAIGN_STATUS_OPTIONS,
  OFFERS_PAGE_SIZE,
  OWNER_LABELS,
  OWNER_OPTIONS,
  describeWindow,
} from "@/lib/promotions/presentation";
import { CAMPAIGNS_KEY, actOnOffer, fetchCampaigns } from "@/lib/promotions/queries";
import type { Campaign } from "@/lib/promotions/campaign";
import type { CampaignStatus } from "@/lib/promotions/campaign-status";
import type { OfferOwner } from "@/lib/promotions/offer-owner";
import { ApiError } from "@/types/api-error";

export function CampaignsPage() {
  const { can } = useAuth();
  const canManage = can("PROMOTION_MANAGE");
  const queryClient = useQueryClient();
  const [status, setStatus] = useState<CampaignStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [owner, setOwner] = useState<OfferOwner | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [editing, setEditing] = useState<Campaign | "new" | null>(null);

  const query = { status, owner, search: debouncedSearch, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...CAMPAIGNS_KEY, query],
    queryFn: () => fetchCampaigns(query),
    placeholderData: keepPreviousData,
  });
  const campaigns = data?.items ?? [];

  const act = useMutation({
    mutationFn: ({ id, action }: { id: string; action: string }) => actOnOffer("campaigns", id, action),
    onSuccess: async () => {
      toast.success("Done.");
      await queryClient.invalidateQueries({ queryKey: CAMPAIGNS_KEY });
    },
    onError: (failure) => toast.error(failure instanceof ApiError ? failure.message : "That did not work."),
  });

  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (owner !== ALL_OPTIONS ? 1 : 0) + (search.trim() ? 1 : 0);

  function reset<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(0);
    };
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Campaigns"
        description="Groups of promotions and coupons, with what they cost. Pausing a campaign switches all of its offers off at once."
        actions={
          canManage ? (
            <Button size="sm" onClick={() => setEditing("new")}>
              <Plus className="size-4" />
              New campaign
            </Button>
          ) : null
        }
      />

      <CampaignOverviewTiles />

      <div className="grid items-start gap-3 xl:grid-cols-[2fr_1fr]">
        <FeastCalendar canManage={canManage} />
        <LowPriceSetting canManage={canManage} />
      </div>

      <FilterBar
        search={<SearchField value={search} onChange={reset(setSearch)} placeholder="Campaign or restaurant" label="Search campaigns" />}
        activeCount={activeCount}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setOwner(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} campaigns` : undefined}
      >
        <FilterSelect label="Status" allLabel="Any status" value={status} options={CAMPAIGN_STATUS_OPTIONS} onChange={reset(setStatus)} />
        <FilterSelect label="Made by" allLabel="Anyone" value={owner} options={OWNER_OPTIONS} onChange={reset(setOwner)} />
      </FilterBar>

      {isLoading ? <Skeleton className="h-28 w-full rounded-2xl" /> : null}

      {isError ? <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} /> : null}

      {data && campaigns.length === 0 ? <EmptyState icon={Rocket} title="No campaign found" description="Create one, or change the filters." /> : null}

      {campaigns.length > 0 ? (
        <ul className="grid gap-3 xl:grid-cols-2">
          {campaigns.map((campaign) => (
            <li key={campaign.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
              <header className="flex flex-wrap items-center gap-2">
                <h2 className="text-sm font-semibold">{campaign.name}</h2>
                <OfferStatusBadge status={campaign.status} />
                <span className="ml-auto text-xs text-muted-foreground">
                  {campaign.owner === "VENDOR" ? (campaign.businessName ?? OWNER_LABELS.VENDOR) : OWNER_LABELS.PLATFORM}
                </span>
              </header>
              {campaign.objective ? <p className="text-sm text-muted-foreground">{campaign.objective}</p> : null}
              {campaign.headline ? (
                <p className="text-sm">
                  Banner: {campaign.headline} ({campaign.feastName})
                </p>
              ) : null}
              {campaign.coupon ? (
                <p className="text-sm">
                  Coupon: {formatFcfa(campaign.coupon.amount)} from {formatFcfa(campaign.coupon.minimumOrder)}, given to {campaign.couponsGiven}{" "}
                  {campaign.couponsGiven === 1 ? "customer" : "customers"}
                </p>
              ) : null}
              <p className="text-xs text-muted-foreground">{describeWindow(campaign.validFrom, campaign.validUntil)}</p>
              <p className="text-xs text-muted-foreground">
                {campaign.promotions} {campaign.promotions === 1 ? "promotion" : "promotions"}, {campaign.coupons}{" "}
                {campaign.coupons === 1 ? "coupon" : "coupons"}. Used {campaign.uses} {campaign.uses === 1 ? "time" : "times"},{" "}
                {formatFcfa(campaign.amountGiven)} given
                {campaign.budget ? ` of a ${formatFcfa(campaign.budget)} budget` : ""}.
              </p>
              {canManage && campaign.status !== "ENDED" ? (
                <div className="flex gap-2">
                  {campaign.owner === "PLATFORM" ? (
                    <Button size="sm" variant="outline" onClick={() => setEditing(campaign)}>
                      Edit
                    </Button>
                  ) : null}
                  {campaign.status === "ACTIVE" ? (
                    <Button size="sm" variant="outline" onClick={() => act.mutate({ id: campaign.id, action: "pause" })}>
                      Pause
                    </Button>
                  ) : (
                    <Button size="sm" variant="outline" onClick={() => act.mutate({ id: campaign.id, action: "resume" })}>
                      Resume
                    </Button>
                  )}
                  <Button size="sm" variant="ghost" onClick={() => act.mutate({ id: campaign.id, action: "end" })}>
                    End
                  </Button>
                </div>
              ) : null}
            </li>
          ))}
        </ul>
      ) : null}

      {data && data.total > OFFERS_PAGE_SIZE ? (
        <PaginationBar page={page} size={OFFERS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      {editing ? <CampaignFormDialog campaign={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} /> : null}
    </div>
  );
}
