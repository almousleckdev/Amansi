import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET() {
  try {
    return NextResponse.json(await apiFetch("/api/v1/vendor/application"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function PUT(request: Request) {
  try {
    const body = await request.formData();
    await apiFetch("/api/v1/vendor/application", { method: "PUT", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
