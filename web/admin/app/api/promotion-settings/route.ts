import { readHandler, replaceHandler } from "@/lib/api/offer-routes";

export const GET = readHandler("/api/v1/admin/promotion-settings");
export const PUT = replaceHandler("/api/v1/admin/promotion-settings");
