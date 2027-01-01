import type { OfferStatus } from "./offer-status";
import type { CampaignStatus } from "./campaign-status";
import { clientFetch } from "@/lib/api/client";
import { OFFERS_PAGE_SIZE } from "./presentation";
import type { Campaign } from "./campaign";
import type { Coupon } from "./coupon";
import type { Feast } from "./feast";
import type { Paged } from "./paged";
import type { PromotionPreview } from "./promotion-preview";
import type { Promotion } from "./promotion";
import type { OfferQuery } from "./offer-query";
import type { CampaignQuery } from "./campaign-query";

export const PROMOTIONS_KEY = ["promotions", "offers"] as const;

export const PROMOTION_PREVIEW_KEY = ["promotions", "preview"] as const;

export const FEASTS_KEY = ["promotions", "feasts"] as const;

export const COUPONS_KEY = ["promotions", "coupons"] as const;

export const CAMPAIGNS_KEY = ["promotions", "campaigns"] as const;

function paramsOf(entries: [string, string][], page: number): string {
  const params = new URLSearchParams({ page: String(page), size: String(OFFERS_PAGE_SIZE) });
  for (const [name, value] of entries) {
    if (value !== "ALL" && value.trim() !== "") params.set(name, value.trim());
  }
  return params.toString();
}

export const offersPath = (resource: "promotions" | "coupons", query: OfferQuery): string =>
  `/api/${resource}?${paramsOf([["status", query.status], ["search", query.search]], query.page)}`;

export const campaignsPath = (query: CampaignQuery): string =>
  `/api/campaigns?${paramsOf([["status", query.status], ["search", query.search]], query.page)}`;

export const fetchPromotions = (query: OfferQuery) => clientFetch<Paged<Promotion>>(offersPath("promotions", query));

export const fetchFeasts = () => clientFetch<Feast[]>("/api/feasts");

export const previewPromotion = (body: unknown) =>
  clientFetch<PromotionPreview>("/api/promotions/preview", { method: "POST", body });

export const fetchCoupons = (query: OfferQuery) => clientFetch<Paged<Coupon>>(offersPath("coupons", query));

export const fetchCampaigns = (query: CampaignQuery) => clientFetch<Paged<Campaign>>(campaignsPath(query));

export const saveOffer = (resource: "promotions" | "coupons" | "campaigns", body: unknown, id?: string) =>
  clientFetch<unknown>(id ? `/api/${resource}/${encodeURIComponent(id)}` : `/api/${resource}`, { method: id ? "PUT" : "POST", body });

export const actOnOffer = (resource: "promotions" | "coupons" | "campaigns", id: string, action: string) =>
  clientFetch<{ status: OfferStatus | CampaignStatus }>(`/api/${resource}/${encodeURIComponent(id)}/${action}`, { method: "POST" });
