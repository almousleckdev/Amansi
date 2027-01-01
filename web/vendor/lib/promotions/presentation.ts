import type { CampaignStatus } from "./campaign-status";
import type { DiscountKind } from "./discount-kind";
import type { DishSelection } from "./dish-selection";
import type { DiscountTarget } from "./discount-target";
import type { OfferStatus } from "./offer-status";
import type { PromotionCoverage } from "./promotion-coverage";
import type { PromotionOccasion } from "./promotion-occasion";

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

export const TARGET_LABELS: Record<DiscountTarget, string> = {
  FOOD: "Your food",
  DELIVERY_FEE: "The delivery fee",
  SERVICE_FEE: "The Naddina commission",
};

export const KIND_LABELS: Record<DiscountKind, string> = {
  PERCENTAGE: "A percentage",
  FIXED: "A fixed amount",
  ONE_FREE: "One bought, one free",
  SET_PRICE: "A set menu at one price",
};

export const SELECTION_LABELS: Record<DishSelection, string> = {
  MENU: "The whole menu",
  GROUPS: "Some menu groups",
  DISHES: "Some dishes",
};

export const OCCASION_LABELS: Record<PromotionOccasion, string> = {
  OTHER: "No special occasion",
  OPENING: "Opening",
  NEW_DISH: "New dish",
  NEW_ADDRESS: "New address",
  ANNIVERSARY: "Anniversary",
  FEAST: "An event of the calendar",
  QUIET_HOURS: "Quiet hours",
  MATCH_NIGHT: "Match night",
  FESTIVAL: "Festival",
};

const toOptions = <T extends string>(labels: Record<T, string>) =>
  (Object.keys(labels) as T[]).map((value) => ({ value, label: labels[value] }));

export const OFFER_STATUS_OPTIONS = toOptions(OFFER_STATUS_LABELS);
export const CAMPAIGN_STATUS_OPTIONS = toOptions(CAMPAIGN_STATUS_LABELS);

export function formatFcfa(amount: number): string {
  return `${amount.toLocaleString("fr-FR")} FCFA`.replace(/\s/g, " ");
}

export function describeDiscount(kind: DiscountKind, value: number): string {
  if (kind === "ONE_FREE") return "One bought, one free";
  if (kind === "SET_PRICE") return `Set menu at ${formatFcfa(value)}`;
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
