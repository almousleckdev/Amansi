import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { ArrivalProof } from "@/lib/deliveries/arrival-proof";

export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  try {
    const proof = await apiFetch<ArrivalProof | undefined>(`/api/v1/admin/deliveries/${encodeURIComponent(id)}/arrival-proof`);
    return NextResponse.json(proof ?? null);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
