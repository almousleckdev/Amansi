import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ALLOWED_ACTIONS = new Set(["approve", "reject", "merge"]);

export async function POST(
  request: Request,
  { params }: { params: Promise<{ suggestionId: string; action: string }> },
) {
  const { suggestionId, action } = await params;
  if (!ALLOWED_ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = action === "approve" ? await request.formData() : await request.json().catch(() => undefined);
    const result = await apiFetch(
      `/api/v1/admin/category-suggestions/${encodeURIComponent(suggestionId)}/${action}`,
      { method: "POST", body },
    );
    return result === undefined ? new NextResponse(null, { status: 204 }) : NextResponse.json(result);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
