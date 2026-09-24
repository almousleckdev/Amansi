import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

type CategoryResponse = {
  id: string;
  kind: string;
  name: string;
  displayOrder: number;
  status: string;
};

export async function GET(request: Request) {
  const params = new URL(request.url).searchParams;
  const kind = params.get("kind") ?? "CUISINE";
  const businessType = params.get("businessType");
  const query = new URLSearchParams({ kind });
  if (businessType) query.set("businessType", businessType);

  try {
    const categories = await apiFetchPublic<CategoryResponse[]>(`/api/v1/categories?${query.toString()}`);
    return NextResponse.json(categories);
  } catch (error) {
    return apiErrorResponse(error);
  }
}
