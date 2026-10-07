import { createHandler, listHandler } from "@/lib/api/offer-routes";

export const GET = listHandler("/api/v1/vendor/coupons", ["status", "search"]);
export const POST = createHandler("/api/v1/vendor/coupons");
