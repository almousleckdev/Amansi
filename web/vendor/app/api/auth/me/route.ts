import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { VendorProfile } from "@/lib/auth/vendor-profile";

export async function GET() {
  try {
    const profile = await apiFetch<VendorProfile>("/api/v1/vendor/staff/me");
    return NextResponse.json(profile);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
