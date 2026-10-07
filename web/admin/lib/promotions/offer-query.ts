import type { FundingParty } from "./funding-party";
import type { OfferOwner } from "./offer-owner";
import type { OfferStatus } from "./offer-status";

export type OfferQuery = {
  status: OfferStatus | "ALL";
  owner: OfferOwner | "ALL";
  funding: FundingParty | "ALL";
  search: string;
  page: number;
};
