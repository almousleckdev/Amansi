import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type Context = { params: Promise<{ categoryId: string }> };

export async function PUT(request: Request, { params }: Context) {
  const { categoryId } = await params;
  try {
    const body = await request.json();
    return NextResponse.json(
      await apiFetch(`/api/v1/admin/categories/${encodeURIComponent(categoryId)}`, { method: "PUT", body }),
    );
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function DELETE(_request: Request, { params }: Context) {
  const { categoryId } = await params;
  try {
    await apiFetch(`/api/v1/admin/categories/${encodeURIComponent(categoryId)}`, { method: "DELETE" });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
