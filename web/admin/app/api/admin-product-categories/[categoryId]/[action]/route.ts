import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const METHOD_BY_ACTION: Record<string, "PUT" | "POST"> = {
  name: "PUT",
  "display-order": "PUT",
  deprecate: "POST",
  reactivate: "POST",
};

async function forward(request: Request, { params }: { params: Promise<{ categoryId: string; action: string }> }) {
  const { categoryId, action } = await params;
  if (METHOD_BY_ACTION[action] !== request.method) {
    return NextResponse.json({ status: 404, detail: "Unknown action." }, { status: 404 });
  }

  try {
    const body = request.method === "PUT" ? await request.json() : undefined;
    await apiFetch(`/api/v1/admin/product-categories/${encodeURIComponent(categoryId)}/${action}`, {
      method: request.method,
      body,
    });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export const PUT = forward;
export const POST = forward;
