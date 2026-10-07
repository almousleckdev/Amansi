import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST(_request: Request, { params }: { params: Promise<{ paymentId: string }> }) {
  const { paymentId } = await params;
  try {
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/payments/${encodeURIComponent(paymentId)}/refund`, { method: "POST" }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}
