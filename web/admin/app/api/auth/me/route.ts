import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { AdminProfile } from "@/lib/auth/admin-profile";

export async function GET() {
  try {
    const profile = await apiFetch<AdminProfile>("/api/v1/admin/users/me");
    return NextResponse.json(profile);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
