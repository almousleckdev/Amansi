import type { CampaignStatus } from "./campaign-status";
import type { DiscountKind } from "./discount-kind";
import type { DiscountTarget } from "./discount-target";
import type { OfferStatus } from "./offer-status";

export const OFFERS_PAGE_SIZE = 20;

export const OFFER_STATUS_LABELS: Record<OfferStatus, string> = {
  DRAFT: "Draft",
  PENDING_APPROVAL: "Waiting for Naddina",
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

export const TARGET_LABELS: Record<DiscountTarget, string> = {
  FOOD: "Your food",
  DELIVERY_FEE: "The delivery fee",
  SERVICE_FEE: "The Naddina commission",
};

export const KIND_LABELS: Record<DiscountKind, string> = { PERCENTAGE: "A percentage", FIXED: "A fixed amount" };

const toOptions = <T extends string>(labels: Record<T, string>) =>
  (Object.keys(labels) as T[]).map((value) => ({ value, label: labels[value] }));

export const OFFER_STATUS_OPTIONS = toOptions(OFFER_STATUS_LABELS);
export const CAMPAIGN_STATUS_OPTIONS = toOptions(CAMPAIGN_STATUS_LABELS);

export function formatFcfa(amount: number): string {
  return `${amount.toLocaleString("fr-FR")} FCFA`.replace(/\s/g, " ");
}

export function describeDiscount(kind: DiscountKind, value: number): string {
  if (kind === "PERCENTAGE") {
    const percent = value / 100;
    return `${Number.isInteger(percent) ? percent : percent.toFixed(2)} % off your food`;
  }
  return `${formatFcfa(value)} off your food`;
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

export function offerActionMessage(status: OfferStatus | CampaignStatus): string {
  return status === "PENDING_APPROVAL" ? "Sent to Naddina for approval." : "Done.";
}
