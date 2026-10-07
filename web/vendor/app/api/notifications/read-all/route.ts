import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST() {
  try {
    await apiFetch("/api/v1/vendor/notifications/read-all", { method: "POST" });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
