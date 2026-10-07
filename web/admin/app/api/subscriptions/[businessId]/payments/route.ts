import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST(request: Request, { params }: { params: Promise<{ businessId: string }> }) {
  const { businessId } = await params;
  try {
    const body = await request.json();
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/subscriptions/${encodeURIComponent(businessId)}/payments`, { method: "POST", body }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}
