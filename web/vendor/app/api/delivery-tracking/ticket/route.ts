import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST() {
  try {
    const ticket = await apiFetch("/api/v1/vendor/delivery-tracking/ws-ticket", { method: "POST" });
    return NextResponse.json(ticket);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
