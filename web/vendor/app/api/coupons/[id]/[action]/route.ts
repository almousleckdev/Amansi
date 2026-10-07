import { actionHandler } from "@/lib/api/offer-routes";

export const POST = actionHandler("/api/v1/vendor/coupons", ["submit", "pause", "resume", "end"]);
