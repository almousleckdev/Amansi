import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const ACTIONS = new Set(["deprecate", "reactivate"]);

export async function POST(_request: Request, { params }: { params: Promise<{ categoryId: string; action: string }> }) {
  const { categoryId, action } = await params;
  if (!ACTIONS.has(action)) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    await apiFetch(`/api/v1/admin/categories/${encodeURIComponent(categoryId)}/${action}`, { method: "POST" });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
