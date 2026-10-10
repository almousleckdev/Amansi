import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/referrals/${encodeURIComponent(id)}/events`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
