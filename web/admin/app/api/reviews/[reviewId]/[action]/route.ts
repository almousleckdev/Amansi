import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["hide", "restore"]);

export async function POST(request: Request, { params }: { params: Promise<{ reviewId: string; action: string }> }) {
  const { reviewId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = action === "hide" ? await request.json() : undefined;
    await apiFetch(`/api/v1/admin/reviews/${encodeURIComponent(reviewId)}/${action}`, { method: "POST", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
