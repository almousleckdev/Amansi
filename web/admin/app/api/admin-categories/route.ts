import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET() {
  try {
    return NextResponse.json(await apiFetch("/api/v1/admin/categories"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function POST(request: Request) {
  try {
    const body = await request.formData();
    return NextResponse.json(await apiFetch("/api/v1/admin/categories", { method: "POST", body }), { status: 201 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
