import { createResourceProxy } from "@/lib/api/resource-proxy";

const proxy = createResourceProxy({
  backendPath: "/api/v1/vendor/deliveries",
  actions: [],
  unknownMessage: "Unknown delivery resource.",
});

export const GET = proxy.GET;
