import type { ReferralStatus } from "./referral-status";

export type ReferralQuery = { status: ReferralStatus | "ALL"; page: number };
