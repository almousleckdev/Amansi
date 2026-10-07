import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function PUT(request: Request, { params }: { params: Promise<{ categoryId: string }> }) {
  const { categoryId } = await params;
  try {
    const formData = await request.formData();
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/product-categories/${encodeURIComponent(categoryId)}/logo`, { method: "PUT", body: formData }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}
