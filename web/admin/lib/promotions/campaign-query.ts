import type { CampaignStatus } from "./campaign-status";
import type { OfferOwner } from "./offer-owner";

export type CampaignQuery = { status: CampaignStatus | "ALL"; owner: OfferOwner | "ALL"; search: string; page: number };
