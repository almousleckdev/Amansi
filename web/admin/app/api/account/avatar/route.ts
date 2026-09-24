import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

export async function POST(request: Request) {
  try {
    const formData = await request.formData();
    return NextResponse.json(await apiFetch("/api/v1/admin/users/me/avatar", { method: "POST", body: formData }));
  } catch (error) {
    return apiErrorResponse(error);
  }
}
