import { NextResponse } from "next/server";
import { forwardParams } from "@/lib/api/forward-params";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { apiFetch } from "@/lib/api/server";

const FORWARDED_PARAMS = ["status", "search", "from", "to", "page", "size"];

export async function GET(request: Request) {
  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/orders?${forwardParams(request, FORWARDED_PARAMS)}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
