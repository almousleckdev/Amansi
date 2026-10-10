import { listHandler } from "@/lib/api/offer-routes";

export const GET = listHandler("/api/v1/admin/referrals", ["status", "inviterCustomerId"]);
