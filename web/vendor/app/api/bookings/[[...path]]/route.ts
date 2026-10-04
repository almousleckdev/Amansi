import { createResourceProxy } from "@/lib/api/resource-proxy";

const proxy = createResourceProxy({
  backendPath: "/api/v1/vendor/bookings",
  actions: ["accept", "decline", "cancel"],
  unknownMessage: "Unknown booking resource.",
});

export const GET = proxy.GET;
export const POST = proxy.POST;
