import { formatFcfa } from "@/lib/settings/presentation";
import type { CampaignStatus } from "./campaign-status";
import type { DiscountKind } from "./discount-kind";
import type { SimpleDiscountKind } from "./simple-discount-kind";
import type { DiscountTarget } from "./discount-target";
import type { Feast } from "./feast";
import type { FundingParty } from "./funding-party";
import type { OfferOwner } from "./offer-owner";
import type { OfferStatus } from "./offer-status";
import type { PromotionAudience } from "./promotion-audience";
import type { PromotionCoverage } from "./promotion-coverage";

export const OFFERS_PAGE_SIZE = 20;

export const OFFER_STATUS_LABELS: Record<OfferStatus, string> = {
  DRAFT: "Draft",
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
export const KIND_LABELS: Record<SimpleDiscountKind, string> = { PERCENTAGE: "A percentage", FIXED: "A fixed amount" };
export const AUDIENCE_LABELS: Record<PromotionAudience, string> = { EVERYONE: "Everyone", NEW_CUSTOMERS: "New customers only" };

const toOptions = <T extends string>(labels: Record<T, string>) =>
  (Object.keys(labels) as T[]).map((value) => ({ value, label: labels[value] }));

export const OFFER_STATUS_OPTIONS = toOptions(OFFER_STATUS_LABELS);
export const CAMPAIGN_STATUS_OPTIONS = toOptions(CAMPAIGN_STATUS_LABELS);
export const OWNER_OPTIONS = toOptions(OWNER_LABELS);
export const FUNDING_OPTIONS = toOptions(FUNDING_LABELS);

export function describeDiscount(kind: DiscountKind, value: number, target: DiscountTarget): string {
  if (kind === "ONE_FREE") return "One bought, one free";
  if (kind === "SET_PRICE") return `Set menu at ${formatFcfa(value)}`;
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

export function describeFeastDates({ startsOn, endsOn }: Feast): string | null {
  if (!startsOn || !endsOn) return null;
  return startsOn === endsOn ? WHEN.format(new Date(startsOn)) : describeWindow(startsOn, endsOn);
}

export function offerStatusVariant(status: OfferStatus | CampaignStatus): "default" | "secondary" | "destructive" {
  if (status === "ACTIVE") return "default";
  if (status === "REJECTED") return "destructive";
  return "secondary";
}

export function describeCoverage({ selection, itemIds, activeDays, activeFrom, activeUntil }: PromotionCoverage): string | null {
  const one = itemIds.length === 1;
  const dishes =
    selection === "MENU" ? null : `On ${itemIds.length} chosen ${selection === "GROUPS" ? (one ? "menu group" : "menu groups") : one ? "dish" : "dishes"}`;
  const days = activeDays && activeDays.length < 7 ? activeDays.map((day) => day.charAt(0) + day.slice(1, 3).toLowerCase()).join(", ") : null;
  const hours = activeFrom && activeUntil ? `${activeFrom.slice(0, 5)} to ${activeUntil.slice(0, 5)}` : null;
  return [dishes, days, hours].filter(Boolean).join(", ") || null;
}
