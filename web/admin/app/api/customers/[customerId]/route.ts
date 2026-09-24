import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function GET(_request: Request, { params }: { params: Promise<{ customerId: string }> }) {
  const { customerId } = await params;
  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/customers/${encodeURIComponent(customerId)}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
