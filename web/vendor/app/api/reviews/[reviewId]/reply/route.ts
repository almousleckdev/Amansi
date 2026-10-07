import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function PUT(request: Request, { params }: { params: Promise<{ reviewId: string }> }) {
  const { reviewId } = await params;
  try {
    const body = await request.json();
    return NextResponse.json(
      await apiFetch(`/api/v1/vendor/reviews/${encodeURIComponent(reviewId)}/reply`, { method: "PUT", body }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}
