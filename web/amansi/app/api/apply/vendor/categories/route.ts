import { NextResponse } from "next/server";
import { backendFetch } from "@/lib/api/backend-fetch";
import { errorResponse } from "@/lib/api/error-response";
import type { CategoryTreeNode } from "@/lib/categories/category-tree-node";

export async function GET() {
  try {
    return NextResponse.json(await backendFetch<CategoryTreeNode[]>("/api/v1/categories/tree"));
  } catch (error) {
    return errorResponse(error);
  }
}
