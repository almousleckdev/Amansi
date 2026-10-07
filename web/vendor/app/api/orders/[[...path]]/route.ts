import { createResourceProxy } from "@/lib/api/resource-proxy";

const proxy = createResourceProxy({
  backendPath: "/api/v1/vendor/orders",
  actions: ["accept", "reject", "prepare", "ready", "cancel"],
  unknownMessage: "Unknown order resource.",
});

export const GET = proxy.GET;
export const POST = proxy.POST;
