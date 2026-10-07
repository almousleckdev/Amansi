import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { CategoryTreeNode } from "@/lib/categories/category-tree-node";

export async function GET() {
  try {
    return NextResponse.json(await apiFetchPublic<CategoryTreeNode[]>("/api/v1/categories/tree"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
