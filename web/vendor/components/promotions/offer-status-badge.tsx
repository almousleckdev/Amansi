import { Badge } from "@/components/ui/badge";
import { CAMPAIGN_STATUS_LABELS, OFFER_STATUS_LABELS, offerStatusVariant } from "@/lib/promotions/presentation";
import type { CampaignStatus } from "@/lib/promotions/campaign-status";
import type { OfferStatus } from "@/lib/promotions/offer-status";

export function OfferStatusBadge({ status }: { status: OfferStatus | CampaignStatus }) {
  const label = status in OFFER_STATUS_LABELS ? OFFER_STATUS_LABELS[status as OfferStatus] : CAMPAIGN_STATUS_LABELS[status as CampaignStatus];
  return <Badge variant={offerStatusVariant(status)}>{label}</Badge>;
}
