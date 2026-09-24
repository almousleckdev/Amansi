import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET(request: Request) {
  const includeDeleted = new URL(request.url).searchParams.get("includeDeleted") === "true";
  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/vendors?includeDeleted=${includeDeleted}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
