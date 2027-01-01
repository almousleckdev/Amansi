import type { GiftTerms } from "./gift-terms";

export type GiftRule = { reason: "WELCOME" | "RETURN"; enabled: boolean; coupon: GiftTerms | null; validDays: number | null };
