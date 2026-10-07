import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET() {
  try {
    return NextResponse.json(await apiFetch("/api/v1/vendor/notifications/unread-count"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
