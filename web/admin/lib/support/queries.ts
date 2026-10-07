import { clientFetch } from "@/lib/api/client";
import { SUPPORT_PAGE_SIZE } from "./presentation";
import type { SupportPage } from "./support-page";
import type { SupportRequest } from "./support-request";
import type { SupportStatus } from "./support-status";

export const SUPPORT_KEY = ["support-requests"] as const;

export function supportPath(status: SupportStatus | "ALL", page: number): string {
  const params = new URLSearchParams({ page: String(page), size: String(SUPPORT_PAGE_SIZE) });
  if (status !== "ALL") params.set("status", status);
  return `/api/driver-support-requests?${params.toString()}`;
}

export const fetchSupportRequests = (status: SupportStatus | "ALL", page: number) =>
  clientFetch<SupportPage>(supportPath(status, page));

export const resolveSupportRequest = (id: string) =>
  clientFetch<SupportRequest>(`/api/driver-support-requests/${encodeURIComponent(id)}/resolve`, { method: "POST" });
