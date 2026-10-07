import { actionHandler } from "@/lib/api/offer-routes";

export const POST = actionHandler("/api/v1/admin/coupons", ["activate", "pause", "resume", "end", "approve", "reject"]);
