import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type Context = { params: Promise<{ categoryId: string }> };

export async function PUT(request: Request, { params }: Context) {
  const { categoryId } = await params;
  try {
    const body = await request.formData();
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/categories/${encodeURIComponent(categoryId)}/image`, { method: "PUT", body }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function DELETE(_request: Request, { params }: Context) {
  const { categoryId } = await params;
  try {
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/categories/${encodeURIComponent(categoryId)}/image`, { method: "DELETE" }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}
