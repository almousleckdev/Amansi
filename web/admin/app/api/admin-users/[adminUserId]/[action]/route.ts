import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["suspend", "reactivate", "reset-password"]);

export async function POST(
  request: Request,
  { params }: { params: Promise<{ adminUserId: string; action: string }> },
) {
  const { adminUserId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = action === "reset-password" ? await request.json() : undefined;
    await apiFetch(`/api/v1/admin/users/${encodeURIComponent(adminUserId)}/${action}`, { method: "POST", body });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
