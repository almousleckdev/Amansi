import { createHandler, listHandler } from "@/lib/api/offer-routes";

export const GET = listHandler("/api/v1/admin/promotions", ["status", "owner", "funding", "search"]);
export const POST = createHandler("/api/v1/admin/promotions");
