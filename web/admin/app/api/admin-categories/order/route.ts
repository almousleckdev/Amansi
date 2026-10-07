import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function PUT(request: Request) {
  try {
    await apiFetch("/api/v1/admin/categories/order", { method: "PUT", body: await request.json() });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
