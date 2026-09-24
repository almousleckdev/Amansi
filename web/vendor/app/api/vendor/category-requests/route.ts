import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { categoryRequestSchema } from "@/lib/validation/category-request-schema";

export async function GET() {
  try {
    return NextResponse.json(await apiFetch("/api/v1/vendor/category-requests"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function POST(request: Request) {
  const parsed = categoryRequestSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json({ status: 400, detail: "A category name and type are required." }, { status: 400 });
  }

  try {
    return NextResponse.json(await apiFetch("/api/v1/vendor/category-requests", { method: "POST", body: parsed.data }), { status: 201 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
