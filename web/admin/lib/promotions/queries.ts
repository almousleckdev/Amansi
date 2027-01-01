import { clientFetch } from "@/lib/api/client";
import { OFFERS_PAGE_SIZE } from "./presentation";
import type { Campaign } from "./campaign";
import type { CouponGiftOverview } from "./coupon-gift-overview";
import type { GiftRule } from "./gift-rule";
import type { CampaignOverview } from "./campaign-overview";
import type { Feast } from "./feast";
import type { PromotionSettings } from "./promotion-settings";
import type { Coupon } from "./coupon";
import type { Paged } from "./paged";
import type { Promotion } from "./promotion";
import type { OfferQuery } from "./offer-query";
import type { CampaignQuery } from "./campaign-query";

export const PROMOTIONS_KEY = ["growth", "promotions"] as const;

export const COUPONS_KEY = ["growth", "coupons"] as const;

export const CAMPAIGNS_KEY = ["growth", "campaigns"] as const;

export const FEASTS_KEY = ["growth", "feasts"] as const;

export const COUPON_GIFTS_KEY = ["growth", "coupon-gifts"] as const;

export const PROMOTION_SETTINGS_KEY = ["growth", "promotion-settings"] as const;

function paramsOf(entries: [string, string][], page: number): string {
  const params = new URLSearchParams({ page: String(page), size: String(OFFERS_PAGE_SIZE) });
  for (const [name, value] of entries) {
    if (value !== "ALL" && value.trim() !== "") params.set(name, value.trim());
  }
  return params.toString();
}

export const offersPath = (resource: "promotions" | "coupons", query: OfferQuery): string =>
  `/api/${resource}?${paramsOf([["status", query.status], ["owner", query.owner], ["funding", query.funding], ["search", query.search]], query.page)}`;

export const campaignsPath = (query: CampaignQuery): string =>
  `/api/campaigns?${paramsOf([["status", query.status], ["owner", query.owner], ["search", query.search]], query.page)}`;

export const fetchPromotions = (query: OfferQuery) => clientFetch<Paged<Promotion>>(offersPath("promotions", query));

export const fetchCoupons = (query: OfferQuery) => clientFetch<Paged<Coupon>>(offersPath("coupons", query));

export const fetchCampaigns = (query: CampaignQuery) => clientFetch<Paged<Campaign>>(campaignsPath(query));

export const fetchCampaignOverview = () => clientFetch<CampaignOverview>("/api/campaigns/overview");

export const fetchFeasts = () => clientFetch<Feast[]>("/api/feasts");

export const saveFeast = (body: unknown, id?: string) =>
  clientFetch<Feast>(id ? `/api/feasts/${encodeURIComponent(id)}` : "/api/feasts", { method: id ? "PUT" : "POST", body });

export const fetchPromotionSettings = () => clientFetch<PromotionSettings>("/api/promotion-settings");

export const savePromotionSettings = (settings: PromotionSettings) =>
  clientFetch<PromotionSettings>("/api/promotion-settings", { method: "PUT", body: settings });

export const fetchCouponGifts = () => clientFetch<CouponGiftOverview>("/api/coupon-gifts");

export const saveCouponBudget = (monthlyBudget: number) =>
  clientFetch<CouponGiftOverview>("/api/coupon-gifts/budget", { method: "PUT", body: { monthlyBudget } });

export const saveGiftRule = (reason: GiftRule["reason"], body: Omit<GiftRule, "reason">) =>
  clientFetch<CouponGiftOverview>(`/api/coupon-gifts/rules/${reason}`, { method: "PUT", body });

export const saveOffer = (resource: "promotions" | "coupons" | "campaigns", body: unknown, id?: string) =>
  clientFetch<unknown>(id ? `/api/${resource}/${encodeURIComponent(id)}` : `/api/${resource}`, { method: id ? "PUT" : "POST", body });

export const actOnOffer = (resource: "promotions" | "coupons" | "campaigns", id: string, action: string, body?: unknown) =>
  clientFetch<unknown>(`/api/${resource}/${encodeURIComponent(id)}/${action}`, { method: "POST", body });
