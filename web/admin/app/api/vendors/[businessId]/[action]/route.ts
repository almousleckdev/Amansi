import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["approve", "reject", "suspend", "reactivate", "deactivate", "delete"]);
const ACTIONS_WITH_REASON = new Set(["reject", "suspend", "deactivate", "delete"]);

export async function POST(
  request: Request,
  { params }: { params: Promise<{ businessId: string; action: string }> },
) {
  const { businessId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = ACTIONS_WITH_REASON.has(action) ? await request.json() : undefined;
    await apiFetch(`/api/v1/admin/vendors/${encodeURIComponent(businessId)}/${action}`, { method: "POST", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
