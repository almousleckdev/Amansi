import { createResourceProxy } from "@/lib/api/resource-proxy";

const proxy = createResourceProxy({
  backendPath: "/api/v1/vendor/bookings",
  actions: ["accept", "decline", "cancel", "tables", "arrived", "no-show", "left", "attendance"],
  collections: ["agenda", "free-times", "free-tables"],
  unknownMessage: "Unknown booking resource.",
});

export const GET = proxy.GET;
export const POST = proxy.POST;
export const PUT = proxy.PUT;
export const DELETE = proxy.DELETE;
