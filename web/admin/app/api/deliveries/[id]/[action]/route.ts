import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["redispatch", "assign", "unlock-code", "force-complete"]);
const ACTIONS_WITH_BODY = new Set(["assign", "unlock-code", "force-complete"]);

export async function POST(request: Request, { params }: { params: Promise<{ id: string; action: string }> }) {
  const { id, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = ACTIONS_WITH_BODY.has(action) ? await request.json() : undefined;
    return NextResponse.json(await apiFetch(`/api/v1/admin/deliveries/${encodeURIComponent(id)}/${action}`, { method: "POST", body }));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
