import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const SIDES = new Set(["INVITER", "INVITEE"]);

export async function PUT(request: Request, { params }: { params: Promise<{ side: string }> }) {
  const { side } = await params;
  if (!SIDES.has(side)) {
    return NextResponse.json({ status: 404, detail: "Unknown reward side." }, { status: 404 });
  }
  try {
    return NextResponse.json(await apiFetch(`/api/v1/admin/referral-reward-policy/${side}`, { method: "PUT", body: await request.json() }));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
