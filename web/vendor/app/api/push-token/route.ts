import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const BACKEND_PATH = "/api/v1/vendor/devices/push-token";

export async function PUT(request: Request) {
  try {
    const body: unknown = await request.json().catch(() => undefined);
    await apiFetch(BACKEND_PATH, { method: "PUT", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function DELETE() {
  try {
    await apiFetch(BACKEND_PATH, { method: "DELETE" });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
