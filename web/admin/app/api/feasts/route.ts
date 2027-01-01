import { createHandler, readHandler } from "@/lib/api/offer-routes";

export const GET = readHandler("/api/v1/admin/feasts");
export const POST = createHandler("/api/v1/admin/feasts");
