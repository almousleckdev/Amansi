import { NextResponse } from "next/server";
import { apiFetchPublic } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import type { MenuCategory } from "@/lib/menu/menu-category";

export async function GET() {
  try {
    return NextResponse.json(await apiFetchPublic<MenuCategory[]>("/api/v1/product-categories"));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
