import { CUSTOMER_APP_ID } from "./customer-app";

const FINGERPRINT = /^([0-9A-F]{2}:){31}[0-9A-F]{2}$/;

export function androidAssetLinks(configured: string) {
  const fingerprints = configured
    .split(",")
    .map((fingerprint) => fingerprint.trim().toUpperCase())
    .filter((fingerprint) => FINGERPRINT.test(fingerprint));
  if (fingerprints.length === 0) return [];
  return [
    {
      relation: ["delegate_permission/common.handle_all_urls"],
      target: {
        namespace: "android_app",
        package_name: CUSTOMER_APP_ID,
        sha256_cert_fingerprints: fingerprints,
      },
    },
  ];
}
