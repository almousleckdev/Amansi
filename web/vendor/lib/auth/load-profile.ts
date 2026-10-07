import "server-only";
import { redirect } from "next/navigation";
import { apiFetch } from "@/lib/api/server";
import { SESSION_EXPIRED_PATH } from "@/lib/auth/constants";
import type { VendorProfile } from "@/lib/auth/vendor-profile";
import { ApiError } from "@/types/api-error";

export async function loadVendorProfile(): Promise<VendorProfile> {
  try {
    return await apiFetch<VendorProfile>("/api/v1/vendor/staff/me");
  } catch (error) {
    if (error instanceof ApiError && (error.status === 401 || error.status === 403)) {
      redirect(SESSION_EXPIRED_PATH);
    }
    throw error;
  }
}
