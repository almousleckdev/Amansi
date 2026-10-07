import type { CampaignStatus } from "./campaign-status";

export type CampaignQuery = { status: CampaignStatus | "ALL"; search: string; page: number };
