import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

type RouteContext = { params: Promise<{ orderId: string }> };

export async function GET(_request: Request, { params }: RouteContext) {
  const { orderId } = await params;
  if (!UUID_PATTERN.test(orderId)) {
    return NextResponse.json({ status: 404, detail: "Unknown order." }, { status: 404 });
  }
  try {
    const tracking = await apiFetch(`/api/v1/vendor/delivery-tracking/orders/${orderId}`, { method: "GET" });
    return NextResponse.json(tracking);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
