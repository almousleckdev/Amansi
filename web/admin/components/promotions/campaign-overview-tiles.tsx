"use client";

import { useQuery } from "@tanstack/react-query";
import { StatTiles } from "@/components/promotions/stat-tiles";
import { CAMPAIGNS_KEY, fetchCampaignOverview } from "@/lib/promotions/queries";
import { formatFcfa } from "@/lib/settings/presentation";

export function CampaignOverviewTiles() {
  const { data } = useQuery({ queryKey: [...CAMPAIGNS_KEY, "overview"], queryFn: fetchCampaignOverview });
  if (!data) return null;
  return (
    <StatTiles
      tiles={[
        { label: "Budget of the live campaigns", value: formatFcfa(data.budget) },
        { label: "Already given", value: formatFcfa(data.amountGiven) },
        { label: "Times used", value: String(data.uses) },
        { label: "Restaurants taking part", value: String(data.restaurants) },
      ]}
    />
  );
}
