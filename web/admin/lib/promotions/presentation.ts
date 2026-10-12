import { formatFcfa } from "@/lib/settings/presentation";
import type { CampaignStatus } from "./campaign-status";
import type { DiscountKind } from "./discount-kind";
import type { DiscountTarget } from "./discount-target";
import type { FundingParty } from "./funding-party";
import type { OfferOwner } from "./offer-owner";
import type { OfferStatus } from "./offer-status";
import type { PromotionAudience } from "./promotion-audience";

export const OFFERS_PAGE_SIZE = 20;

export const OFFER_STATUS_LABELS: Record<OfferStatus, string> = {
  DRAFT: "Draft",
  PENDING_APPROVAL: "Waiting for approval",
  ACTIVE: "Live",
  PAUSED: "Paused",
  ENDED: "Ended",
  REJECTED: "Refused",
};

export const CAMPAIGN_STATUS_LABELS: Record<CampaignStatus, string> = {
  ACTIVE: "Live",
  PAUSED: "Paused",
  ENDED: "Ended",
};

export const OWNER_LABELS: Record<OfferOwner, string> = { PLATFORM: "Naddina", VENDOR: "Restaurant" };
export const FUNDING_LABELS: Record<FundingParty, string> = {
  PLATFORM: "Paid by Naddina",
  VENDOR: "Paid by the restaurant",
  SPLIT: "Shared",
};
export const TARGET_LABELS: Record<DiscountTarget, string> = {
  FOOD: "The food",
  DELIVERY_FEE: "The delivery fee",
  SERVICE_FEE: "The Naddina commission",
};
export const KIND_LABELS: Record<DiscountKind, string> = { PERCENTAGE: "A percentage", FIXED: "A fixed amount" };
export const AUDIENCE_LABELS: Record<PromotionAudience, string> = { EVERYONE: "Everyone", NEW_CUSTOMERS: "New customers only" };

const toOptions = <T extends string>(labels: Record<T, string>) =>
  (Object.keys(labels) as T[]).map((value) => ({ value, label: labels[value] }));

export const OFFER_STATUS_OPTIONS = toOptions(OFFER_STATUS_LABELS);
export const CAMPAIGN_STATUS_OPTIONS = toOptions(CAMPAIGN_STATUS_LABELS);
export const OWNER_OPTIONS = toOptions(OWNER_LABELS);
export const FUNDING_OPTIONS = toOptions(FUNDING_LABELS);

export function describeDiscount(kind: DiscountKind, value: number, target: DiscountTarget): string {
  const what = target === "FOOD" ? "off the food" : target === "DELIVERY_FEE" ? "off the delivery fee" : "off the commission";
  if (kind === "PERCENTAGE") {
    const percent = value / 100;
    return percent === 100 && target === "DELIVERY_FEE" ? "Free delivery" : `${Number.isInteger(percent) ? percent : percent.toFixed(2)} % ${what}`;
  }
  return `${formatFcfa(value)} ${what}`;
}

const WHEN = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function describeWindow(from: string, until: string): string {
  return `${WHEN.format(new Date(from))} to ${WHEN.format(new Date(until))}`;
}

export function offerStatusVariant(status: OfferStatus | CampaignStatus): "default" | "secondary" | "destructive" | "outline" {
  if (status === "ACTIVE") return "default";
  if (status === "REJECTED") return "destructive";
  if (status === "PENDING_APPROVAL") return "outline";
  return "secondary";
}
