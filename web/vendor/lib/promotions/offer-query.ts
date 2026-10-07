import type { OfferStatus } from "./offer-status";

export type OfferQuery = { status: OfferStatus | "ALL"; search: string; page: number };
