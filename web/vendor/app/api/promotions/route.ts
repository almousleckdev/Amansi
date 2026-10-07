import { createHandler, listHandler } from "@/lib/api/offer-routes";

export const GET = listHandler("/api/v1/vendor/promotions", ["status", "search"]);
export const POST = createHandler("/api/v1/vendor/promotions");
