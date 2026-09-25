import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ACTIONS_WITH_REASON = new Set(["block", "delete"]);
const ALLOWED_ACTIONS = new Set(["block", "unblock", "delete"]);

export async function POST(
  request: Request,
  { params }: { params: Promise<{ customerId: string; action: string }> },
) {
  const { customerId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = ACTIONS_WITH_REASON.has(action) ? await request.json() : undefined;
    await apiFetch(`/api/v1/admin/customers/${encodeURIComponent(customerId)}/${action}`, { method: "POST", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
