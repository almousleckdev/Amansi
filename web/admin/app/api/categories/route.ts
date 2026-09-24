import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { isCategoryKind } from "@/lib/categories/types";

export async function GET(request: Request) {
  const kind = new URL(request.url).searchParams.get("kind") ?? "CUISINE";
  if (!isCategoryKind(kind)) {
    return NextResponse.json({ status: 400, detail: "A valid category kind is required." }, { status: 400 });
  }

  try {
    return NextResponse.json(await apiFetch(`/api/v1/categories?kind=${kind}`));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
