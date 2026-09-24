import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST(request: Request, { params }: { params: Promise<{ productId: string }> }) {
  const { productId } = await params;

  try {
    const formData = await request.formData();
    const result = await apiFetch(`/api/v1/vendor/catalog/products/${encodeURIComponent(productId)}/images`, {
      method: "POST",
      body: formData,
    });
    return NextResponse.json(result, { status: 201 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
