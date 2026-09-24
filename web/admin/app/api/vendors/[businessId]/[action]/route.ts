import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["approve", "suspend", "reactivate", "deactivate"]);

export async function POST(
  _request: Request,
  { params }: { params: Promise<{ businessId: string; action: string }> },
) {
  const { businessId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    await apiFetch(`/api/v1/admin/vendors/${encodeURIComponent(businessId)}/${action}`, { method: "POST" });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
