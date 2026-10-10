import type { NextConfig } from "next";
import path from "node:path";

const nextConfig: NextConfig = {
  output: "standalone",
  outputFileTracingRoot: path.join(__dirname, "../.."),
  async headers() {
    return [
      {
        source: "/firebase-messaging-sw.js",
        headers: [
          { key: "Content-Type", value: "application/javascript; charset=utf-8" },
          { key: "Cache-Control", value: "no-cache, no-store, must-revalidate" },
        ],
      },
    ];
  },
  async redirects() {
    return [
      { source: "/analytics/orders", destination: "/orders", permanent: true },
      { source: "/analytics/customers", destination: "/customers", permanent: true },
      { source: "/analytics/vendors", destination: "/vendors", permanent: true },
      { source: "/analytics/drivers", destination: "/drivers", permanent: true },
      { source: "/analytics/deliveries", destination: "/deliveries", permanent: true },
      { source: "/delivery/tasks", destination: "/deliveries", permanent: true },
    ];
  },
};

export default nextConfig;
